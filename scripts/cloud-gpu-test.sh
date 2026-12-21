#!/usr/bin/env bash
# One-shot test run on a rented AMD GPU box (Docker + ROCm driver installed).
# Usage: scripts/cloud-gpu-test.sh <git-url> <branch> [arch]
#   e.g. scripts/cloud-gpu-test.sh https://github.com/Murali5/fast-hadamard-transform.git rocm-rdna gfx1100
# Writes test-<arch>-<date>.log in the current directory. Shut the box down afterwards.
set -euo pipefail
URL=$1; BRANCH=$2; ARCH=${3:-$(rocminfo 2>/dev/null | grep -om1 'gfx[0-9a-f]\+' || echo unknown)}
IMAGE=${ROCM_IMAGE:-rocm/pytorch@sha256:fe66c7b7b2d746d028471685eab44b399c8a31b89a66bf5ca6c6473cd5432fb1}
LOG=$PWD/test-$ARCH-$(date +%F).log
docker run --rm --device=/dev/kfd --device=/dev/dri --group-add video --ipc=host \
  -e PYTORCH_ROCM_ARCH="$ARCH" -e URL="$URL" -e BRANCH="$BRANCH" "$IMAGE" bash -c '
set -eo pipefail
python3 -c "import torch; print(\"torch\", torch.__version__, \"hip\", torch.version.hip); print(\"gpu\", torch.cuda.get_device_name(0), torch.cuda.get_device_properties(0).gcnArchName)"
git clone -q --branch "$BRANCH" "$URL" /work && cd /work && git log --oneline -1
python3 -m pip install -q --break-system-packages pytest einops scipy
python3 -m pip install -v --no-build-isolation --break-system-packages . 2>&1 | tail -3
python3 tests/check_reference_matrices.py
python3 -m pytest tests -rfEsxX -q 2>&1 | tail -60
python3 benchmarks/benchmark_fast_hadamard_transform.py 2>&1 | tail -40 || echo "benchmark failed"
' 2>&1 | tee "$LOG"
echo "Log: $LOG"
