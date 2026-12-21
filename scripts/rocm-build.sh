#!/usr/bin/env bash
# Compile a port inside the official ROCm PyTorch image (no GPU needed).
# Usage: scripts/rocm-build.sh <port-dir> [arch-list]
set -euo pipefail
PORT=$(realpath "$1")
ARCHS=${2:-"gfx1100;gfx942"}
IMAGE=${ROCM_IMAGE:-rocm/pytorch@sha256:fe66c7b7b2d746d028471685eab44b399c8a31b89a66bf5ca6c6473cd5432fb1}
docker run --rm -v "$PORT":/src:ro -w /work -e PYTORCH_ROCM_ARCH="$ARCHS" -e MAX_JOBS="$(nproc)" "$IMAGE" bash -c '
set -eo pipefail; cp -r /src/. /work/
python3 -c "import torch; print(\"torch\", torch.__version__, \"hip\", torch.version.hip)"
hipcc --version | head -2
# Probe: what WARP_SIZE does each target get?
printf "%s\n" "#include \"csrc/vendor.h\"" "#define S(x) #x" "#define XS(x) S(x)" \
  "#ifdef __HIP_DEVICE_COMPILE__" "#pragma message(\"WARP_SIZE=\" XS(WARP_SIZE))" "#endif" > /tmp/probe.hip
for a in ${PYTORCH_ROCM_ARCH//;/ }; do echo "probe $a:"; hipcc -DUSE_ROCM=1 -I/work --offload-arch=$a -c /tmp/probe.hip -o /tmp/p.o 2>&1 | grep -E "WARP_SIZE=|warning|error" || true; done
python3 -m pip wheel --no-build-isolation --no-deps -v . -w /tmp/dist 2>&1
ls -la /tmp/dist
'
