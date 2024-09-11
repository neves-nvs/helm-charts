#
# Copyright (C) 2017-2019 Dremio Corporation. This file is confidential and private property.
#

#/bin/bash
set -e

apt-get update
apt-get install -y curl jq bsdmainutils
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
chmod +x kubectl
mv kubectl /usr/local/bin/kubectl
