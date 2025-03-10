#
# Copyright (C) 2017-2019 Dremio Corporation. This file is confidential and private property.
#

#/bin/bash
set -e

SECRET_NAME=$1
CONFIG_TEMPLATE_PATH=$2
ENABLE_HTTP_BASIC_AUTH=$3
NAMESPACE=$4
COORDINATOR_SERVICE_ACCOUNT=$5
ROLES_MAPPING_TEMPLATE_PATH=$6

# Read kubernetes openid JWKS.
#   Start proxy to authenticate to the API server.
kubectl proxy --port=8187 &
until curl --silent --output /dev/null http://127.0.0.1:8187/api; do
echo "Waiting for kubectl proxy to start..."
sleep 1
done
#   Read JWKS.
JWKS=$(curl -s http://127.0.0.1:8187/openid/v1/jwks)
echo "JWKS = $JWKS"

# Extract the modulus and the exponent.
JWKS_N=$(echo "$JWKS" | jq -r '.keys[0].n')
JWKS_E=$(echo "$JWKS" | jq -r '.keys[0].e')

# Convert base64url to padded base64.
base64url_to_base64() {
local INPUT=$1
INPUT="${INPUT//-/+}"
INPUT="${INPUT//_/\/}"
local pad=$(( (4 - (${#INPUT} % 4)) % 4 ))
echo "${INPUT}$(printf '=%.0s' $(seq 1 $pad))"
}

# Convert them from base64url to base64
JWKS_N=$(base64url_to_base64 "$JWKS_N")
JWKS_E=$(base64url_to_base64 "$JWKS_E")

# Convert them to hex.
JWKS_N=$(echo "$JWKS_N" | base64 -d | hexdump -v -e '/1 "%02X"')
JWKS_E=$(echo "$JWKS_E" | base64 -d | hexdump -v -e '/1 "%02X"')

# Create an ASN.1 structure for the public key.
cat > key.cnf <<EOL
asn1=SEQUENCE:rsa_key
[ rsa_key ]
modulus=INTEGER:0x$JWKS_N
pubExp=INTEGER:0x$JWKS_E
EOL

# Generate the PEM file from the ASN.1.
openssl asn1parse -genconf key.cnf -out public_key.der
PEM=$(openssl rsa -in public_key.der -inform DER -pubin -outform PEM)

# Trim BEGIN header and concatenate other lines as required by OpenSearch.
set +e
INDEX=0
FORMATTED_PEM=""
while IFS= read -r LINE; do
((INDEX++))
if [ "$INDEX" -eq 1 ]; then
    continue
fi
FORMATTED_PEM+="$LINE"
done <<< "$PEM"
set -e

# Read config and replace PEM in it.
CONFIG=$(cat "$CONFIG_TEMPLATE_PATH")
CONFIG="${CONFIG//<FORMATTED_PEM>/$FORMATTED_PEM}"
CONFIG="${CONFIG//<ENABLE_HTTP_BASIC_AUTH>/$ENABLE_HTTP_BASIC_AUTH}"
echo "CONFIG: $CONFIG"

# Read roles_mapping.yml and replace service account name in it.
ROLES_MAPPING=$(cat $ROLES_MAPPING_TEMPLATE_PATH)
ROLES_MAPPING="${ROLES_MAPPING//<NAMESPACE>/$NAMESPACE}"
ROLES_MAPPING="${ROLES_MAPPING//<COORDINATOR_SERVICE_ACCOUNT>/$COORDINATOR_SERVICE_ACCOUNT}"

# Create the Kubernetes secret, make sure it does not exist before creating it.
kubectl delete secret $SECRET_NAME --ignore-not-found
kubectl create secret generic $SECRET_NAME \
--from-literal=config.yml="$CONFIG" \
--from-literal=roles_mapping.yml="$ROLES_MAPPING" \
--dry-run=client -o yaml | kubectl apply -f -
