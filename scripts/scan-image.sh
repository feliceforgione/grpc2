#!/usr/bin/env bash
# Builds one of the images CI publishes and scans it with Grype, failing when it
# has a critical vulnerability that a fixed package version already resolves.
# The pre-push hooks in .pre-commit-config.yaml run it for each image whose
# files changed in the push.
#
# Usage: scripts/scan-image.sh <image-name> <dockerfile> <build-context>
set -euo pipefail

if [[ $# -ne 3 ]]; then
    echo "Usage: $0 <image-name> <dockerfile> <build-context>" >&2
    exit 2
fi

image_name="$1"
dockerfile="$2"
build_context="$3"
image_tag="grpc2-${image_name}:grype-scan"
# The ignore rules, found from the script's folder so it works from any directory.
grype_config="$(dirname "$0")/../.grype.yaml"

if ! command -v grype >/dev/null; then
    echo "grype is not installed; see https://github.com/anchore/grype#installation" >&2
    exit 1
fi

# Remove the image when done, scan passed or not. The build cache is kept, so
# the next build of the same files is fast.
trap 'docker image rm --force "$image_tag" >/dev/null 2>&1 || true' EXIT

docker build --quiet --tag "$image_tag" --file "$dockerfile" "$build_context" >/dev/null
grype "docker:$image_tag" --config "$grype_config" --only-fixed --fail-on critical
