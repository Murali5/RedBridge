Thanks for this, `WARP_SIZE`/`vendor.h` split is a clean way to keep one source tree across backends.

We rebased this branch on current `master` and needed two small additions to get it working on consumer RDNA GPUs (wave32, e.g. gfx110x): `WARP_SIZE` was fixed at CDNA's 64, which silently produces wrong results on wave32 targets via the `__shfl_xor` lane-offset wraparound, not a crash. We also fixed `CachedWheelsCommand` trying to fetch a prebuilt CUDA wheel on ROCm/MUSA instead of building from source.

Happy to push these as commits onto this branch/PR if that's easier for you, or to open a separate PR against `master` that layers on top of this one — whichever you'd prefer. Let us know and we'll do that one.
