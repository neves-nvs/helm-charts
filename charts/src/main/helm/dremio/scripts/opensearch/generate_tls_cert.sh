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
ROOT_CA_FILE_NAME=$2
CERT_FILE_NAME=$3
DOMAIN_NAMES=$4

# Set variables for certificate details
COMPANY="Dremio"
ORG="Enginnering"

# Generate a private key for the root CA.
openssl genpkey -algorithm RSA -out ${ROOT_CA_FILE_NAME}-key.pem -pkeyopt rsa_keygen_bits:2048

# Generate a self-signed root CA certificate.
openssl req -x509 -new -nodes -key ${ROOT_CA_FILE_NAME}-key.pem -sha256 -days 3650 -out ${ROOT_CA_FILE_NAME}.pem -subj "/C=US/ST=CA/L=San Francisco/O=$COMPANY/OU=$ORG/CN=root-ca"

# Generate a private key.
openssl genpkey -algorithm RSA -out ${CERT_FILE_NAME}-key.pem -pkeyopt rsa_keygen_bits:2048

# Split DOMAIN_NAMES by comma and assign to an array.
IFS=',' read -ra DOMAINS <<< "$DOMAIN_NAMES"

# Get the first domain for the commonName_default.
FIRST_DOMAIN="${DOMAINS[0]}"

# Generate alt_names section dynamically.
ALT_NAMES=""
for i in "${!DOMAINS[@]}"; do
ALT_NAMES+="DNS.$((i+1)) = ${DOMAINS[i]}"$'\n'
done

# Create a CSR for the certificate with the DNS name.
openssl req -new -key ${CERT_FILE_NAME}-key.pem -out ${CERT_FILE_NAME}.csr -subj "/C=US/ST=CA/L=San Francisco/O=$COMPANY/OU=$ORG/CN=${FIRST_DOMAIN}"

# Create a config file for SANs.
cat > ${CERT_FILE_NAME}-ext.cnf <<EOL
[ req ]
default_bits       = 2048
distinguished_name = req_distinguished_name
req_extensions     = req_ext
x509_extensions    = v3_ca # The extensions to add to the self-signed cert

[ req_distinguished_name ]
countryName                 = Country Name (2 letter code)
countryName_default         = US
stateOrProvinceName         = State or Province Name (full name)
stateOrProvinceName_default = CA
localityName                = Locality Name (eg, city)
localityName_default        = San Francisco
organizationName            = Organization Name (eg, company)
organizationName_default    = $COMPANY
organizationalUnitName      = Organizational Unit Name (eg, section)
organizationalUnitName_default = $ORG
commonName                  = Common Name (e.g. server FQDN or YOUR name)
commonName_default          = ${FIRST_DOMAIN}
commonName_max              = 64

[ req_ext ]
subjectAltName = @alt_names

[ alt_names ]
${ALT_NAMES}
EOL

# Sign the the CSR with the root CA
openssl x509 -req -in ${CERT_FILE_NAME}.csr -CA ${ROOT_CA_FILE_NAME}.pem -CAkey ${ROOT_CA_FILE_NAME}-key.pem -CAcreateserial -out ${CERT_FILE_NAME}.pem -days 365 -sha256 -extfile ${CERT_FILE_NAME}-ext.cnf -extensions req_ext

# Create the Kubernetes secret, make sure it does not exist before creating it.
kubectl delete secret $SECRET_NAME --ignore-not-found
kubectl create secret generic $SECRET_NAME \
--from-file=${CERT_FILE_NAME}.pem \
--from-file=${CERT_FILE_NAME}-key.pem \
--from-file=${ROOT_CA_FILE_NAME}.pem \
--dry-run=client -o yaml | kubectl apply -f -
