# Does it run on AMD?

Status of CUDA-dependent AI repos on AMD GPUs. "Works" requires a test report in `reports/`; everything else is from checking the upstream repo.

Last checked: 2026-12-22.

| Repo | Licence | CUDA files | AMD status | Tested GPU / ROCm | Notes |
|---|---|---|---|---|---|
| [Dao-AILab/causal-conv1d](https://github.com/Dao-AILab/causal-conv1d) | BSD-3 | 3 | Upstream HIP support | — | |
| [Dao-AILab/fast-hadamard-transform](https://github.com/Dao-AILab/fast-hadamard-transform) | BSD-3 | 1 | Open unmerged PRs | MI200 (PR #11), MI300X / ROCm 7.0 (PR #21) — by PR authors | PRs [#11](https://github.com/Dao-AILab/fast-hadamard-transform/pull/11), [#21](https://github.com/Dao-AILab/fast-hadamard-transform/pull/21) both conflict with master; no consumer RDNA testing. RedBridge rebase + RDNA fix: [Murali5/fast-hadamard-transform@rocm-rdna](https://github.com/Murali5/fast-hadamard-transform/tree/rocm-rdna), compiles for gfx1100/gfx942 ([report](reports/fast-hadamard-transform-build-2026-12-22.md)), not GPU-tested yet |
| [ashawkey/torch-ngp](https://github.com/ashawkey/torch-ngp) | MIT | 5 | None | — | Stale since 2023 |
| [erikwijmans/Pointnet2_PyTorch](https://github.com/erikwijmans/Pointnet2_PyTorch) | Unlicense | 4 | None | — | |
| [facebookresearch/pytorch3d](https://github.com/facebookresearch/pytorch3d) | BSD | 39 | Reported building on AMD | — | See upstream issues |
| [graphdeco-inria/gaussian-splatting](https://github.com/graphdeco-inria/gaussian-splatting) | Non-commercial | 0 (submodules) | — | — | Licence excludes it |
| [hustvl/Vim](https://github.com/hustvl/Vim) | Apache-2.0 | 23 | Unclear | — | Closed "Adding ROCm Support" PR, 2025-01 |
| [mit-han-lab/torchsparse](https://github.com/mit-han-lab/torchsparse) | MIT | 20 | None | — | Stale since 2025-02 |
| [nerfstudio-project/gsplat](https://github.com/nerfstudio-project/gsplat) | Apache-2.0 | 80 | Several open ROCm PRs (incl. RDNA4 `gfx1201`) | — | Test the PRs rather than re-port |
| [NVIDIA/MinkowskiEngine](https://github.com/NVIDIA/MinkowskiEngine) | Custom | 42 | None | — | Stale since 2024 |
| [NVlabs/nvdiffrast](https://github.com/NVlabs/nvdiffrast) | NVIDIA non-commercial | 5 | None | — | Licence excludes it |
| [NVlabs/tiny-cuda-nn](https://github.com/NVlabs/tiny-cuda-nn) | Custom | 19 | None | — | Licence check needed |
| [OpenGVLab/InternImage](https://github.com/OpenGVLab/InternImage) | MIT | 11 | None | — | DCNv3 op; stale since 2025-03 |
| [rusty1s/pytorch_cluster](https://github.com/rusty1s/pytorch_cluster) | MIT | 8 | Upstream ROCm support | — | |
| [rusty1s/pytorch_scatter](https://github.com/rusty1s/pytorch_scatter) | MIT | 7 | Upstream ROCm support | — | |
| [state-spaces/mamba](https://github.com/state-spaces/mamba) | Apache-2.0 | 13 | Upstream HIP support | — | |
| [traveller59/spconv](https://github.com/traveller59/spconv) | Apache-2.0 | 1 (codegen via cumm) | None | — | Hard: generated kernels |

Submit a result: open an issue with your GPU, ROCm version, PyTorch version, commands, and output.
