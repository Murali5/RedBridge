<!-- Draft section to add to upstream README.md, after the existing "Installation" section. -->

## Installation (ROCm)

Requirements:
- A ROCm build of PyTorch (`torch.version.hip` is set), `<<ROCm version>>` or newer.
- `FAST_HADAMARD_TRANSFORM_FORCE_BUILD` does not need to be set on ROCm — no prebuilt wheels exist for ROCm, so the build always compiles from source.

```
git clone https://github.com/Dao-AILab/fast-hadamard-transform.git fast-hadamard-transform
cd fast-hadamard-transform
PYTORCH_ROCM_ARCH=gfx1100 pip install -v --no-build-isolation .
```

Set `PYTORCH_ROCM_ARCH` to your GPU's target(s), semicolon-separated for more than one (e.g. `PYTORCH_ROCM_ARCH="gfx1100;gfx942"`).

Supported/tested targets:

| Target | Architecture | Status |
|---|---|---|
| gfx1100 | RDNA3 (wave32) | `<<gfx1100 results>>` |
| gfx942 | CDNA3 (wave64) | `<<gfx942 results>>` |
