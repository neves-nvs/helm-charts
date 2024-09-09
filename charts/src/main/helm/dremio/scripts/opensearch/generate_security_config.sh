#
# Copyright (C) 2017-2019 Dremio Corporation
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#

#/bin/bash
set -e

SECRET_NAME=$1
CONFIG_TEMPLATE_PATH=$2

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
echo "CONFIG: $CONFIG"

# Create the Kubernetes secret, make sure it does not exist before creating it.
kubectl delete secret $SECRET_NAME --ignore-not-found
kubectl create secret generic $SECRET_NAME \
--from-literal=config.yml="$CONFIG" \
--dry-run=client -o yaml | kubectl apply -f -
