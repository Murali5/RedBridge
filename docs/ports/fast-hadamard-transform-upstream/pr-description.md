# [DRAFT] ROCm support for consumer/RDNA GPUs (builds on #21)

**Status: draft, not posted.** Placeholders marked `<<...>>` need real GPU results before this goes up.

## What this does

Adds a ROCm/HIP build path so `fast-hadamard-transform` compiles and runs correctly on AMD GPUs, including consumer RDNA cards (gfx110x/gfx120x), not just the CDNA (gfx9, wave64) targets.

This is a rebase and small extension of #21 (multi-backend support, `@yeahdongcn`) which added the HIP/MUSA backend plumbing (`Backend` enum in `setup.py`, `csrc/vendor.h` for CUDA/HIP/MUSA header and macro indirection). On top of that it adds:

1. **Per-target warp size instead of #21's hard-coded 64.** `WARP_SIZE` now resolves to 64 only under `__GFX9__` (CDNA: MI100/MI200/MI300), and 32 everywhere else, including RDNA (wave32).
2. **Build-from-source on non-CUDA backends.** `setup.py`'s `CachedWheelsCommand` only looks for a prebuilt wheel when the detected backend is CUDA; ROCm and MUSA always build from source, since no prebuilt wheels exist for those targets.
3. Formatting-only `setup.py` churn from #21 reverted, so the diff is the functional delta. #21's `_cuda.cu` -> `_gpu.cu` rename and its `#ifndef USE_ROCM` guards around `cudaFuncSetAttribute` are kept: both are required (hipify maps `fast_hadamard_transform.cpp` and `fast_hadamard_transform_cuda.cu` to the same `fast_hadamard_transform_hip.o`, and HIP's `hipFuncSetAttribute` rejects a typed kernel pointer).
4. Tests for the 12N/20N/28N/40N entry points (previously untested) against an independent fp64 reference.

## Why the WARP_SIZE change is necessary

The kernel uses `kWarpSize = MIN(kNThreads, WARP_SIZE)` and does a butterfly exchange with `__shfl_xor` across that warp. #21 sets `WARP_SIZE` to 64 for all ROCm targets, which is right for CDNA (gfx9, wave64) but wrong for RDNA, where HIP compiles wave32 by default. On a wave32 target the last butterfly step calls `__shfl_xor(x, 32)`; lane 32 is outside the wave, so HIP returns the calling lane's own value and the step computes `sign*x + x` (0 or 2x). Results are silently wrong: no crash, no NaN.

`WARP_SIZE` is now 64 only under `__GFX9__` and 32 otherwise. Erring low is safe: with 32 on a wave64 GPU, shuffles stay inside 32-lane groups and the cross-warp step goes through shared memory with `__syncthreads()`. Erring high is what breaks, so unknown future targets get 32.

The macro lives in `csrc/vendor.h`, guarded by `#ifdef USE_ROCM`, so the CUDA path is untouched — `WARP_SIZE` stays `32` there, `kSmemExchangeSize` keeps using `std::min`, and `__shfl_xor_sync` keeps its CUDA signature with the mask argument.

## The wheel-lookup fix

`CachedWheelsCommand.run()` previously checked only `FORCE_BUILD` before trying to download a prebuilt CUDA wheel from GitHub Releases. On ROCm/MUSA there is no such wheel, so the download would 404 (or silently fetch the wrong artifact) before falling back to a source build. The fix adds `backend != Backend.CUDA` to the same condition, so ROCm and MUSA always build from source — `FAST_HADAMARD_TRANSFORM_FORCE_BUILD` is irrelevant on those backends and doesn't need to be set.

## Build verified

Compiles for `gfx1100;gfx942` in `rocm/pytorch@sha256:fe66c7b7…` (torch 2.15.0+rocm10.2.0, HIP 7.17). Device-side `WARP_SIZE` resolves to 32 on gfx1100 and 64 on gfx942.

## Tested GPUs

| GPU | Arch | ROCm | PyTorch | Result |
|---|---|---|---|---|
| `<<gfx1100 device, e.g. Radeon RX 7900 XTX>>` | gfx1100 (RDNA3, wave32) | `<<ROCm version>>` | `<<PyTorch version>>` | `<<gfx1100 results: pass/fail counts, max abs/rel error>>` |
| `<<gfx942 device, e.g. MI300X>>` | gfx942 (CDNA3, wave64) | `<<ROCm version>>` | `<<PyTorch version>>` | `<<gfx942 results>>` |

## Building on ROCm

```bash
git clone https://github.com/Dao-AILab/fast-hadamard-transform.git
cd fast-hadamard-transform
PYTORCH_ROCM_ARCH=gfx1100 pip install -v --no-build-isolation .
```

No extra environment variables are required beyond a ROCm build of PyTorch (`torch.version.hip` set) and `PYTORCH_ROCM_ARCH` for the target(s) to build for; the backend is detected automatically and source is always built (see wheel-lookup fix above).

## Alternative

If `@yeahdongcn` would rather fold this directly into #21, that works too — this PR exists only so the RDNA fix and the wheel-lookup fix aren't blocked on that PR's own timeline. Happy to close this in favor of an update to #21, or to rebase again once #21 lands. Tagging `@jeffdaily` since #11 covers ROCm from the CDNA/MI200 side and the two should probably converge on one approach rather than ship conflicting ROCm paths.
