# Gen AI log: Task #5, Hearing Aid requirements

- Date: 2026-12-26 (English revision)
- Member: Afifah
- Task: #5, draft requirements for Hearing Aid (8 to 12 items with numeric criteria)
- AI tool: Claude (claude.ai)
- Repo: hearing-aid-pkl

## Prompts

1. Asked for a Hearing Aid requirements draft in English, with 8 to 12 items, each with a numeric acceptance criterion.
2. Asked for the same content as a file that can be copied into docs/.

## AI output used

- A 12-row requirements table (REQ-HA-01 to REQ-HA-12) covering latency, frequency range, gain, feedback stability, feedback cancellation, compression ratio and timing, noise suppression, speech intelligibility (STOI), equivalent input noise, distortion, and real-time operation.

## Problems found in AI output

- The AI had no access to the repo, so the targets are proposals and do not come from the team's earlier draft.
- The first draft lacked a test method for each item. The table was later extended by the team, and the final version uses a different structure (test assumptions, metric, verification, tracker task).

## My verification

- Checked that the item count is within 8 to 12 and that each item has a number.
- Compared the targets with the reviewer's note (English requirement) and with the feedback-loop and DRC tasks that depend on them.
- The numbers are still proposals and need agreement with Agat and Suja.

## Changes I made to the AI output

- Replaced the draft with the team version (H-01 to H-11) after the team agreed on the structure.
- Mapped each requirement to a tracker task.
