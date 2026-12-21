# RedBridge Plan

Goal: make CUDA-only AI libraries run on AMD GPUs, upstream-first, so the community can install and use them.

## Focus

1. **Long-tail research ports for consumer AMD cards.** Popular research repos (3D, Gaussian splatting, NeRF, vision) whose small custom CUDA extensions block install on AMD. Ship each as a `pip install`-able wheel. Big frameworks (PyTorch, vLLM, llama.cpp) and datacenter cards are out of scope — AMD and upstream already cover them.
2. **"Does it run on AMD?" compatibility list.** Public table of AI repos with status, GPU, ROCm version, and workaround. Anyone can submit a report. It pulls in users and tells us what to port next.

## Decisions

- **Test hardware: cloud AMD GPUs.** Local machine (RX 560X `gfx803`, Vega iGPU `gfx902`) is not ROCm-supported; use it only for editing and builds, never as proof.
  - Primary target: one consumer RDNA card (Radeon 7900-class, `gfx1100`) — what most community users own.
  - Secondary: one datacenter CDNA card (MI300X, `gfx942`) — catches wave64 bugs.
- **Upstream-first.** Every port is offered as a PR to the original project. Maintain a RedBridge fork only if upstream declines.
- **One ROCm version per release**, stated in the README. Add versions only when users ask.

## Phases

| # | Phase | Do | Done when | Estimate |
|---|---|---|---|---|
| 1 | Pick the target | Shortlist 5 research repos with custom CUDA extensions using the criteria below; pick one. Record every repo checked as the first rows of the compatibility list | One repo + one cloud GPU type chosen; `COMPATIBILITY.md` started | 1 weekend |
| 2 | Prove it | HIPIFY, hand-fix the rest, run upstream tests on cloud GPU | Correctness criteria below pass | 1–2 weeks (small lib); months if CUTLASS-heavy |
| 3 | Release v0.1 | Upstream PR (or fork), pip wheel, Docker image, README, benchmarks, one self-hosted/cloud CI runner | A stranger installs it without messaging us; CI runs on every PR | 1–2 weeks |
| 4 | Open to community | CONTRIBUTING.md, starter issues, GPU test-report issue template that feeds the compatibility list | First outside contribution (port or test report) merged | ongoing |
| 5 | Expand | More libraries and GPUs, wider CI matrix | Each release tested on ≥2 GPU architectures | ongoing |

## Phase 1: selection criteria

A candidate must have all of:

1. Real use — a popular research repo (stars, forks, open "AMD support?" issues) that we or people we know actually run.
2. CUDA-only kernels today.
3. No ROCm port upstream or in an active fork (check issues, PRs, and forks first — llama.cpp, vLLM, bitsandbytes, flash-attention already have AMD paths).
4. Small kernel surface — count `.cu` files and kernels; prefer under ~20 kernels for the first port.
5. Permissive licence (MIT / Apache-2.0 / BSD). Never port NVIDIA proprietary code.

## Phase 2: correctness

- The library's own test suite passes on the AMD GPU.
- Outputs match CUDA reference outputs within a stated tolerance (e.g. `rtol=1e-3` fp16). Generate reference outputs once on a rented NVIDIA GPU and commit them.

### Known HIPIFY gaps (expect hand work)

- Inline PTX → rewrite in HIP or use AMD intrinsics.
- Hard-coded warp size 32 → use `warpSize`; CDNA is wave64.
- CUTLASS / cuBLASLt → Composable Kernel / hipBLASLt.
- Per kernel, consider a Triton rewrite instead of conversion if it is less work.

## Cloud GPU cost control

- Do conversion and compilation locally; rent the GPU only to run tests and benchmarks.
- Script the setup (Docker image based on an official `rocm/*` image) so a fresh instance is testing within minutes.
- Shut instances down after each session.

## Team roles

- **Porting lead:** kernels and HIP conversion.
- **Build and release:** packaging, Docker, CI.
- **Community and docs:** guides, issues, test reports.

## Risks

- **Duplicate work** — mitigated by criterion 3.
- **Fork rot** — mitigated by upstream-first.
- **Cloud cost** — mitigated by local builds + scripted setup + shutdown discipline.
- **Licensing** — open-source only.

## Deferred

- Porting scanner tool: HIPIFY already reports unconverted code. Build one only if that proves insufficient.
