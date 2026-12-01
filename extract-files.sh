#!/bin/sh
set -eu

if [ "$#" -ne 3 ]; then
    printf 'Usage: %s SOURCE_DIR DESTINATION_DIR DIRECTORY_NAME\n' "$0" >&2
    exit 2
fi

source_dir=$1
destination_dir=$2
directory_name=$3

if [ ! -d "$source_dir" ]; then
    printf 'Source directory does not exist: %s\n' "$source_dir" >&2
    exit 2
fi

if [ ! -d "$destination_dir" ]; then
    printf 'Destination directory does not exist: %s\n' "$destination_dir" >&2
    exit 2
fi

case "$directory_name" in
    ''|.|..|*/*)
        printf 'Directory name must be a single path component\n' >&2
        exit 2
        ;;
esac

destination_path=$destination_dir/$directory_name
mkdir -p "$destination_path"
cp -a "$source_dir"/. "$destination_path"/
