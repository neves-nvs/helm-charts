# Polaris Helm Chart

The Apache Polaris Helm chart is a subchart of the Dremio Helm chart.

There is currently no publicly available release of Apache Polaris Helm chart. 

Until there is a public release, the Polaris chart must be manually packaged and published.

The chart is currently being published to the following OCI Helm repository in GCP Artifact
Registry: `oci://us-west1-docker.pkg.dev/dremio-1093/dc-helm-repo/polaris`.

https://console.cloud.google.com/artifacts/docker/dremio-1093/us-west1/dc-helm-repo/polaris

Jenkins builds are configured to pull the chart from this location.

## Building the Dremio EE Chart with Polaris Subchart

Since the Polaris subchart requires login to Artifact Registry, the Helm Maven plugin may fail to
pull the subchart when building the Dremio EE chart, if the necessary credentials are not available.

See https://cloud.google.com/artifact-registry/docs/helm/authentication for more information on
configuring Helm to authenticate with Artifact Registry.

The Helm Maven plugin execution has been disabled because of that. If you want to run this plugin
locally:

```shell
./mvnw clean package -Phelm
```

## Packaging and Publishing Polaris Helm Chart

If a new Polaris Helm chart version is available and should be published, the following steps can be
used to package and publish the Polaris Helm chart:

```bash
#!/bin/bash
set -e

while [ "$1" != "" ]; do
    case $1 in
        --polaris-repo ) shift
                  polaris_repo=$1
                  ;;
        * )       echo "Invalid argument"
                  exit 1
    esac
    shift
done

if [[ -z "$polaris_repo" ]]; then
  echo "Polaris repository is required (--polaris-repo)"
  exit 1
fi

echo Preparing Helm chart...
date=$(env TZ=UTC date +'%Y%m%d%H%M')
git_sha=$(git -C "$polaris_repo" rev-parse --short HEAD)
version="0.1.0+$date.$git_sha"
helm package "${polaris_repo}/helm/polaris" --version "$version" --dependency-update --destination .

echo
echo Pushing Helm chart...
gcloud auth configure-docker us-west1-docker.pkg.dev
helm push "polaris-$version.tgz" oci://us-west1-docker.pkg.dev/dremio-1093/dc-helm-repo
```

The script requires the `polaris_repo` argument, which is the path to a local git repository
containing the Polaris Helm chart.

The script packages the Polaris Helm chart and pushes it to the GCP Artifact Registry. You must have
the necessary permissions to push the chart to the Artifact Registry.