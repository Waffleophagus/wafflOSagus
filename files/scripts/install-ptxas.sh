#!/usr/bin/env bash
set -euo pipefail

# Install NVIDIA's ptxas (PTX assembler) on its own, without the rest of the
# CUDA toolkit. The pinned version ships with CUDA 13.0.2. To bump it, take the
# cuda_nvcc version and linux-x86_64 sha256 from the matching manifest:
# https://developer.download.nvidia.com/compute/cuda/redist/redistrib_<cuda>.json
PTXAS_VERSION="13.0.88"
PTXAS_SHA256="48e35be3cfbf4b4fbc16828eaec8a7048ee789403049dc409f7b643d6259cf7a"

ARCH="$(uname -m)"
if [[ "${ARCH}" != "x86_64" ]]; then
  echo "Unsupported architecture: ${ARCH}"
  exit 1
fi

NAME="cuda_nvcc-linux-x86_64-${PTXAS_VERSION}-archive"
URL="https://developer.download.nvidia.com/compute/cuda/redist/cuda_nvcc/linux-x86_64/${NAME}.tar.xz"

# Clang resolves the ptxas symlink and treats the parent of its bin/ directory
# as the CUDA root, so keep the bin/ptxas layout.
DEST="/usr/lib/cuda"

echo "Installing ptxas ${PTXAS_VERSION}..."

WORKDIR="$(mktemp -d)"
trap 'rm -rf "${WORKDIR}"' EXIT

curl -fLsS --retry 5 "${URL}" -o "${WORKDIR}/cuda_nvcc.tar.xz"
echo "${PTXAS_SHA256}  ${WORKDIR}/cuda_nvcc.tar.xz" | sha256sum -c -
tar -C "${WORKDIR}" -xJf "${WORKDIR}/cuda_nvcc.tar.xz" "${NAME}/bin/ptxas" "${NAME}/LICENSE"

install -Dm0755 "${WORKDIR}/${NAME}/bin/ptxas" "${DEST}/bin/ptxas"
install -Dm0644 "${WORKDIR}/${NAME}/LICENSE" "${DEST}/LICENSE"
ln -sf "${DEST}/bin/ptxas" /usr/bin/ptxas

ptxas --version
