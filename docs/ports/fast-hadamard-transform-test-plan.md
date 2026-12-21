# fast-hadamard-transform: test plan (T04 + T05)

Written 2026-12-22. Nothing here has run on a GPU. Local results below are CPU-only reference checks.

## Reference (decision D1 assumed: fp64 CPU reference, no CUDA rental)

- Power-of-2 path: upstream `hadamard_transform_ref` (scipy), unchanged.
- 12N/20N/28N/40N: `tests/hadamard_special_ref.py`, fp64 numpy, `kron(H_M, scipy.hadamard(2^k))` applied in factored form. Layout read from `csrc/fast_hadamard_transform_gpu.cu`: element index = chunk*2^k + j, chunk transform is the special MxM matrix.
- Proof: `python tests/check_reference_matrices.py` (plain python, numpy, scipy). It asserts H·Hᵀ = M·I for M = 12, 20, 28, 40, equality with the matrices parsed from `csrc/fast_hadamard_transform_special.h`, and that the factored reference equals the explicit Kronecker product. Passed locally.
- Not proven locally: that the kernel's thread/warp/shared-memory data movement realises this layout. Only the GPU run shows that.
- No `.pt` reference files are generated. If D1 is rejected, T13 (CUDA reference) is still open.

## Cases (`tests/test_fast_hadamard_transform.py`)

- `test_fast_hadamard_transform` (upstream, power-of-2): dims 1..32768 incl. 137, fp32/fp16/bf16, batch 15, forward and backward.
- `test_fast_hadamard_transform_special` (new): M in {12, 20, 28, 40}; dtypes fp32/fp16/bf16; batch 1 and 15; dims M*2^k for k = 2..10 (all supported dims, max 12288/20480/28672/40960; k = 8 is the kNThreads=64 config, the wave32/wave64-sensitive one), plus 1, M, 4M-1, 12M (non-power-of-2 multiple), 12M+5 (padded, not a multiple of 4M). Forward only; tolerance as upstream (2 x pytorch-dtype error + atol; fp32 3e-3, fp16 5e-3, bf16 5e-2).
- `test_fast_hadamard_transform_special_backward` (new): dims M*{4,32,256,1024}. 20N/28N/40N are marked xfail: the special matrices are not symmetric, so the interface's backward (re-apply forward) is not the true gradient. Expect 3 dtypes x 3 xfail + 3 pass for 12N. Report xfail as xfail, with the exact output. This is an upstream defect, not a port bug; do not fix silently.
- The library has no backward kernel; "backward" above means the autograd rule in the Python interface. For any item with no backward at all, the report says "skipped, N/A".

## Per-GPU run (one rented session, batched; Docker from an official `rocm/pytorch` tag)

Targets: gfx1100 (primary, wave32), gfx942 (secondary, wave64). gfx803/gfx902 local results never count. Record GPU, gfx, ROCm, PyTorch in the report.

```
python tests/check_reference_matrices.py
pip install -e . --no-build-isolation   # as the README says; anything extra is a bug
python -c "import torch; print(torch.version.hip, torch.cuda.get_device_name(0), torch.cuda.get_device_properties(0).gcnArchName)"
pytest -v -rA tests/test_fast_hadamard_transform.py 2>&1 | tee pytest-<gfx>.log
pytest -v -rA -s tests/test_fast_hadamard_transform.py -k special 2>&1 | tee special-<gfx>.log   # prints per-case max diff
```

Report (`reports/fast-hadamard-transform-<gfx>-<date>.md`): pass/fail/skip/xfail counts as printed, max abs error and max rel error per (M, dtype) from the `-s` log, failures verbatim. Do not loosen tolerances; if one is changed, say so. Compare wave32 vs wave64 failures for k = 8 and neighbouring dims (k = 7, 9).
