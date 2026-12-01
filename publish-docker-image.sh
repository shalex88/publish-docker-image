#!/usr/bin/env bash
set -euo pipefail

usage() {
    printf 'Usage: %s SOURCE_DIR IMAGE_REFERENCE\n' "$0" >&2
}

if [[ $# -ne 2 || -z "$2" ]]; then
    usage
    exit 2
fi

source_dir=$1
image_reference=$2

if [[ ! -d "$source_dir" ]]; then
    printf 'Source directory does not exist: %s\n' "$source_dir" >&2
    exit 2
fi

source_dir="$(cd -- "$source_dir" >/dev/null && pwd -L)"
source_dir=${source_dir%/}
if [[ -z "$source_dir" || "$source_dir" == "/" ]]; then
    printf 'Source directory must not be the filesystem root\n' >&2
    exit 2
fi
source_dir_name=${source_dir##*/}

if [[ ! "$image_reference" =~ ^[^/:[:space:]]+/[^/:[:space:]]+:[^/:[:space:]]+$ ]]; then
    printf 'IMAGE_REFERENCE must match <user>/<repo>:<tag>\n' >&2
    exit 2
fi

if ! command -v docker >/dev/null 2>&1; then
    printf 'Docker CLI is required but was not found in PATH\n' >&2
    exit 127
fi

docker login

dockerfile=$(mktemp)
trap 'rm -f -- "$dockerfile"' EXIT

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
{
    cat <<'DOCKERFILE'
# syntax=docker/dockerfile:1
FROM alpine:3
COPY . /data/
RUN <<'INSTALL'
cat > /usr/local/bin/extract-files <<'EXTRACTOR'
DOCKERFILE
    cat "$script_dir/extract-files.sh"
    cat <<'DOCKERFILE'
EXTRACTOR
chmod +x /usr/local/bin/extract-files
INSTALL
ARG SOURCE_DIR_NAME
ENV SOURCE_DIR_NAME=$SOURCE_DIR_NAME
CMD ["/bin/sh", "-c", "exec /usr/local/bin/extract-files /data /output \"$SOURCE_DIR_NAME\""]
DOCKERFILE
} > "$dockerfile"

docker build --build-arg "SOURCE_DIR_NAME=$source_dir_name" -f "$dockerfile" -t "$image_reference" "$source_dir"
docker push "$image_reference"
