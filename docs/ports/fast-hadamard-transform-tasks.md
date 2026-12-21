# fast-hadamard-transform: remaining work to Phase 3 (v0.1)

Last updated: 2026-12-22. Owner of this plan: project-manager.
Upstream: Dao-AILab/fast-hadamard-transform (BSD-3). Local branch: `ports/fast-hadamard-transform` `rocm-rdna` (master e7706fa + 4 commits, not pushed).

## Status

- **Phase 1:** done. Target chosen. `COMPATIBILITY.md` row exists (last checked 2026-12-21).
- **Phase 2:** in progress. Local port done and reviewed. Open gap: only the power-of-2 path is tested; the 12N/20N/28N/40N kernels (kNThreads=64) are untested upstream and differ between wave32 (gfx1100) and wave64 (gfx942).
- **Compile check:** `scripts/rocm-build.sh` in Docker (`rocm/pytorch:latest`, `gfx1100;gfx942`) is still running. Result not read yet. Nothing is proven by it; it only shows the code compiles.
- **Tests on AMD hardware:** none run. No cloud GPU rented.

Phase 2 "done when":
- Upstream test suite passes on gfx1100: not met.
- Upstream test suite passes on gfx942: not met.
- Outputs match reference within stated tolerance: not met. Reference source needs decision D1.

Phase 3 "done when" (none met): upstream PR or fork; pip wheel; Docker image; README; benchmarks; CI runner on every PR.

Estimate, elapsed: about 2 weeks if cloud sessions are booked promptly. Local work is about 3 days; cloud sessions are about 1 day of rental time; fix contingency is 1–3 days; release is 1–2 days.

## Status update 2026-12-22

- Done: T04+T05 (12N/20N/28N/40N tests + fp64 reference, `721a5a8`), T07 (upstream master still `e7706fa`), T18 + README draft (`docs/ports/fast-hadamard-transform-upstream/`), compile check (`reports/fast-hadamard-transform-build-2026-12-22.md`).
- D1 resolved: upstream tests already use a CPU reference (scipy); no NVIDIA rental (T13 dropped).
- D5 resolved: image pinned to `rocm/pytorch@sha256:fe66c7b7…` (torch 2.15.0+rocm10.2.0).
- Branch pushed to fork: `Murali5/fast-hadamard-transform@rocm-rdna`.
- Cloud run script ready: `scripts/cloud-gpu-test.sh`. Blocked on D2 (user: spending cap, rent gfx1100 + gfx942).
- Found upstream bug: backward of 20N/28N/40N is wrong (matrices not symmetric); tests mark it xfail.
- Skipped as low value: T02 (design doc for an existing port), T03 (covered by review), T14 (upstream benchmark exists).

## Tasks

"Ready now" means it needs no GPU, no outward action, and no output from another task. Owner names match `.claude/agents/`.

| ID | Task | Owner | Done when | Est. | Depends on | Status |
|---|---|---|---|---|---|---|
| T01 | Read compile result for `gfx1100;gfx942`. Record the `WARP_SIZE` probe output per target in the design doc. | senior-developer | Both targets compile with no errors. Probe output recorded. Any failure becomes a new task. | 30 min after Docker finishes | Running Docker job | Blocked on running job (monitor only) |
| T02 | Write `docs/ports/fast-hadamard-transform.md`: kernel inventory (1 `.cu` file; power-of-2 and 12N/20N/28N/40N variants), per-kernel strategy, wave32/wave64 table per target, build path (source build for HIP, CUDA wheel path kept for CUDA), licence check. | solution-architect | Doc committed on the port branch and passed review. | 2 h | None | Ready now |
| T03 | Wave-size audit of the 12N/20N/28N/40N path (kNThreads=64). Check every reduction, shuffle, shared-memory layout and index assumption under wave32 and wave64. | senior-code-reviewer | Findings ranked `file:line`, or "No blocking findings" with the checks listed. Run on the post-T07 base. | 1–2 h | T07 (base confirmed) | Ready now |
| T04 | CPU reference generator. Use fp64 Hadamard for every size in the upstream tests plus the 12N/20N/28N/40N sizes. Fixed seeds. Save to `tests/reference/` as `.pt`. Reference matrices for 12N–40N must come from an independent construction and pass `H·Hᵀ = nI`. Write the test plan: fp32/fp16/bf16; sizes 1, 2, 12, non-multiples, large; batch 1 and >1. Backward is N/A (the library has no backward); the report must say "skipped, N/A". | senior-qa | Script runs on CPU. Reference files and test plan committed. | 3 h | D1 for the CUDA half only | Ready now (CPU only) |
| T05 | Add pytest cases for 12N/20N/28N/40N sizes in the upstream test style. Compute references in-test via fp64 so this does not wait on T04. | senior-developer | Tests collect locally (`pytest --collect-only`). Reviewed by T03 reviewer. No GPU run. | 2 h | None | Ready now |
| T06 | Re-check upstream for new ROCm/HIP work: PRs, issues and forks of Dao-AILab/fast-hadamard-transform since 2026-12-21, via `gh` (read-only). Update the `COMPATIBILITY.md` row if anything changed. | project-manager | Dated note with the queries and results. | 15 min | None | Ready now |
| T07 | Fetch upstream master (fetch only). If it moved past e7706fa, rebase `rocm-rdna` locally and record the new base. Do not push. | senior-developer | Branch base equals current upstream master, or documented as current. | 30–60 min | None | Ready now |
| T08 | Fix findings from T03 (only if any). Re-review. | senior-developer, then senior-code-reviewer | Reviewer says "No blocking findings" on the final diff. | 2–4 h | T03 | Ready after T03 (local) |
| T09 | Build the wheel for `gfx1100;gfx942` locally with the source build path. Install into a clean venv. Confirm the wheel name and that the CUDA wheel download is not used on HIP. | senior-developer | Wheel built and installs locally. Build log saved. Not treated as proof of correctness. | 1–2 h | T01, T07, T08 | Blocked on T01 |
| T10 | Cloud session A, gfx1100 (RDNA3, 7900-class). Run upstream tests, T05 tests, T04 reference comparison, and T15 install check in one session. Write `reports/fast-hadamard-transform-gfx1100-<date>.md` with GPU, gfx, ROCm, PyTorch, commands, pass/skip/fail counts, max abs/rel error. | user (rent, cap spend, shut down); senior-qa (run and report) | Report complete. Failures reported as observed. | 2–3 h rental; QA 2 h around it | T04, T05, T09, T16 (README final), D2 | Blocked on D2 and rental |
| T11 | Cloud session B, gfx942 (MI300X). Same batch as T10, plus benchmarks (T14). | user; senior-qa | Report `reports/fast-hadamard-transform-gfx942-<date>.md` complete. | 2–3 h rental | T10 scripts, D2 | Blocked on D2 and rental |
| T12 | Fix failures from T10/T11. Reproduce on CPU reference where possible before renting again. Review, then re-run. | senior-developer, senior-code-reviewer, senior-qa | Failing cases pass or are documented as known failures with the exact output. | 1–3 days if non-trivial | T10 or T11 failures | Conditional |
| T13 | CUDA reference generation on a rented NVIDIA GPU. Only if D1 requires CUDA references. | user; senior-qa | Reference files from CUDA committed. Cross-check against T04 agrees within tolerance. | 1 h rental | D1, D2 | Blocked on D1 (recommend skip) |
| T14 | Benchmark script for representative sizes, fp16/bf16, on gfx1100 and gfx942. Report only AMD numbers unless T13 is done. | senior-developer (script); senior-qa (run in T10/T11) | Script runs. Numbers appear only in completed reports with versions stated. | Script 2 h | None for script | Script ready now; run blocked on T10/T11 |
| T15 | Install-from-scratch check: fresh container from a pinned `rocm/pytorch` tag, follow only the README, `pip install` the wheel, run smoke test. Run inside the T10 session. | senior-qa | Smoke test passes with nothing outside the README. Any extra step is logged as a bug. | 1 h | T16, T17, T09, D5 | Blocked on T10 session |
| T16 | README: install steps, supported gfx targets, one stated ROCm version (D5), tested-GPU table that lists only completed reports. | senior-developer (draft); senior-qa (verify) | README matches what T15 did. | Draft 2 h | D5 | Draft ready now; tested rows after T10/T11 |
| T17 | Dockerfile from the pinned `rocm/pytorch` tag. Installs the wheel and test deps. Build locally. | senior-developer | Image builds locally. Smoke test passes in T15 on cloud. | 2 h | T09, D5 | Ready after T09 (local) |
| T18 | Upstream PR draft, kept local: rebased branch, PR description, comment text for #21 and #11. Placeholders for GPU results. Nothing posted. | senior-developer; reviewed by senior-code-reviewer | Draft reviewed. Ready to post once D3 is given and T10/T11 pass. | 1 h | T08 | Ready now (draft only) |
| T19 | Post upstream: open PR (or comment on #21/#11) with the completed reports. | senior-developer posts after user approval | PR or comment live with links to reports. | 30 min | D3, T10, T11 passing | Blocked on approval and results |
| T20 | Fork under RedBridge, only if upstream declines or cannot take a push. | user | Fork exists; PR path decided. | 1 h | T19 outcome, D3 | Blocked on upstream response |
| T21 | CI. PR-triggered compile-only workflow on a hosted runner (no GPU). GPU tests stay on demand or nightly, only with D4 approval. | senior-developer (workflow); user (runner decision) | Compile workflow runs on every PR. GPU job set up if approved. | 3 h | T09 | Compile job ready after T09; GPU job blocked on D4 |
| T22 | Release v0.1: tag, GitHub release with the wheel, Docker image push, README links. | senior-developer prepares; user approves publish | Stranger install from README works (T15 evidence). Release live. | 2 h | T10, T11, T15, T17, D3, D5 | Blocked on approval and evidence |
| T23 | Update `COMPATIBILITY.md` row from the completed reports only, with links to `reports/`. | project-manager | Row lists GPU, ROCm, PyTorch and links. No "works" without a report. | 30 min | T10, T11 | Blocked on reports |
| T24 | Create GitHub issues, one bounded task each, from the open rows above. | project-manager | Issues exist and link to this file. | 1 h | D3 | Drafts ready now; creation blocked on approval |

Not in scope: Phase 4 starter issues and the GPU test-report template.

## Decisions and approvals needed

- **D1. Reference source.** Accept an fp64 CPU Hadamard reference (exact maths, no NVIDIA rental) as the primary reference? PLAN.md Phase 2 currently says CUDA reference outputs from a rented NVIDIA GPU. Accepting this means PLAN.md changes. Recommendation: accept, and skip T13.
- **D2. Cloud spend.** Approve two rental sessions (gfx1100 and gfx942, about 2–3 h each) with one re-run each as contingency. Set a hard cap and shutdown after each session.
- **D3. Outward actions, each approved separately.** (a) push `rocm-rdna` to a fork, (b) comment on or open upstream PRs (#21, #11), (c) create GitHub issues (T24), (d) publish the release, wheel or Docker image (T22). Recommendation: only (a) and (d) after T10/T11 pass.
- **D4. GPU CI runner.** Hosted compile-only CI now. A GPU runner runs continuously if left on, which is the largest recurring cost. Approve it only with a schedule (on demand or nightly) and a cap.
- **D5. ROCm version for v0.1.** `rocm/pytorch:latest` floats and is not reproducible. Pick one pinned tag for the README, Dockerfile and both cloud sessions.

## Cloud GPU budget flags

- The compile check runs locally in Docker. Keep it there.
- T03, T04, T05, T07, T08 and T09 need no GPU. Do not rent for them.
- Book both AMD sessions once, after T05, T09, T04 and T16 are done. Do not debug on the rented GPU. Reproduce failures on CPU first.
- No NVIDIA rental unless D1 requires it.
- A running GPU CI runner is the largest recurring cost. Avoid it unless D4 is approved.
