# fast-hadamard-transform: ROCm compile check, 2026-12-22

Compile only. No GPU run; local GPUs (gfx803, gfx902) are not ROCm-supported.

- Branch: `Murali5/fast-hadamard-transform@rocm-rdna` (`4116fbc`)
- Image: `rocm/pytorch@sha256:fe66c7b7b2d746d028471685eab44b399c8a31b89a66bf5ca6c6473cd5432fb1` (`latest` on 2026-12-22)
- torch 2.15.0+rocm10.2.0, HIP 7.17.26434
- Targets: `PYTORCH_ROCM_ARCH="gfx1100;gfx942"`
- Command: `scripts/rocm-build.sh ports/fast-hadamard-transform`

## Result

- Wheel built: `fast_hadamard_transform-1.1.0-cp312-cp312-linux_x86_64.whl` (6.0 MB). No compiler warnings besides the probe.
- `WARP_SIZE` probe: gfx1100 → 32, gfx942 → 64.

## Failures hit on the way (fixed)

1. `ninja: multiple rules generate .../fast_hadamard_transform_hip.o`: hipify maps `fast_hadamard_transform.cpp` and `fast_hadamard_transform_cuda.cu` to the same object. #21's `_gpu.cu` rename is required; restored.
2. `no matching function for call to 'hipFuncSetAttribute'`: #21's `#ifndef USE_ROCM` guards are required; restored.

Both were reverted earlier on a code-review recommendation that turned out wrong.
