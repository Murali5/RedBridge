# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

RedBridge: community-built libraries and tools that make CUDA-based AI projects run on AMD GPUs.

## Current state

The repo has no source code, build system, or tests yet (only `README.md` and `LICENSE`, MIT). When you add a build system, test runner, or top-level layout, update this file with the commands and architecture.

## Team (`.claude/agents/`)

Port workflow: `solution-architect` (design in `docs/ports/<repo>.md`) → `senior-developer` (code) → `senior-code-reviewer` (read-only review) → `senior-qa` (cloud AMD GPU tests, `reports/`). `project-manager` tracks `PLAN.md` phases and `COMPATIBILITY.md`.

`.claude-flow/` is local ruflo/claude-flow tooling state, not project code. Do not commit it.
