## Why

Users had to know OpenSpec's steps and type its commands. They want to talk naturally and be guided with clear, clickable choices (ADR 0038).

## What Changes

- New kit skill `spec-flow`: detect the phase from the conversation, run the OpenSpec skill, show a phase line, offer 2-4 options (clickable where the harness allows).
- Kit rule 3 points to it. Migration 0007 removes manual OpenSpec commands from project docs.

## Impact

- New capability: `spec-flow`. Kit: `AGENTS.md`, `.agents/skills/spec-flow/`, migration 0007. README.
