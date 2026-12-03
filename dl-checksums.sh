#!/usr/bin/env sh
set -e
MIRROR=https://github.com/alexellis/arkade/releases/download
DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT

# https://github.com/alexellis/arkade/releases/download/0.8.28/arkade

dl()
{
    local ver="$1"
    local os="$2"
    local arch="$3"
    local platform="${os}-${arch}"
    local suffix=""
    if [ "${os}" = "linux" ];
    then
        if [ "${arch}" != "amd64" ];
        then
            suffix="-${arch}"
        fi
    elif [ "${os}" = "darwin" ];
    then
        suffix="-${os}"
        if [ "${arch}" != "amd64" ];
        then
            suffix="${suffix}-${arch}"
        fi
    else
        suffix=".exe"
    fi
    local exe="arkade${suffix}"
    local url="${MIRROR}/${ver}/${exe}.sha256"
    local lfile="${DIR}/${ver}-${exe}.sha256"
    if ! curl -fsSL --proto '=https' --tlsv1.2 -o "$lfile" "$url"; then
        echo "ERROR: failed to download $url" >&2
        exit 1
    fi
    local sum
    sum=$(awk 'NR==1 {print $1}' "$lfile")
    if ! printf '%s' "$sum" | grep -Eq '^[0-9a-f]{64}$'; then
        echo "ERROR: invalid sha256 '$sum' from $url" >&2
        exit 1
    fi
    printf "    # %s\n" "$url"
    printf "    %s: sha256:%s\n" "$platform" "$sum"
}

dl_ver() {
    local ver="$1"
    printf "  '%s':\n" "$ver"
    dl "$ver" darwin amd64
    dl "$ver" darwin arm64
    dl "$ver" linux amd64
    dl "$ver" linux arm64
    dl "$ver" linux armhf
    dl "$ver" windows amd64
}

for v in "${@:-0.12.1}"; do
    dl_ver "$v"
done
