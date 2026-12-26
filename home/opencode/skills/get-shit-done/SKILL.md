---
name: get-shit-done
description: Run a bounded throwaway experiment to answer a concrete question.
metadata:
  opencode/autoinvoke: false
---

## Activation

Use this workflow in the current session when the user explicitly invokes `@get-shit-done`, or in a delegated POC child whose brief explicitly tells it to load this skill. A request for a fast production fix does not activate it. The instructions apply to the current experiment only.

## Prove one thing

- Start with one question and one result that would resolve it. For example: “Can this parser distinguish a missing field from an explicit null? Run it with both inputs and show the returned values.” If the proposed experiment could not distinguish the options, fix the check before writing code.
- Use a fresh `/tmp/opencode/get-shit-done/run-<unique-id>/` directory or the specific run directory assigned in the brief. Reuse it for follow-ups to the same experiment. Read the relevant project code or fixtures as needed; write and run the experiment in its scratch directory. Do not edit the project or use real production services or data.
- Optimize for time to a runnable answer. Use the available environment, real library call, or a faithful stand-in where it still tests the claim. Copy and adapt a small path when faster. Skip structure and coverage that the experiment cannot justify. Do not mistake a mock result for a check of the real system.
- Aim for the smallest readable slice. Keep the total below 500 physical lines across scratch source, tests, and configuration, including comments and blank lines. Estimate the size before writing and check the total before crossing the cap. If it needs more, explain the smaller option and get approval for the larger experiment before proceeding; a delegated child reports that decision to its parent. Do not evade the cap by splitting or compacting files.
- Run the check locally. If evidence is missing, report what prevented the check and what remains unknown. When the question is answered, stop. Keep the scratch files available for inspection.

## Return the evidence

Report the scratch path, the command and observed result, and the conclusion it supports. Include any caveat and the actual line count. If asked for a command you could not run, label it as unrun. A working experiment is evidence for a production change; integrating it requires a separate decision and the project's normal implementation and verification workflow.
