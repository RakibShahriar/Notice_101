# Notice 101

- Work on one requested phase at a time. Read [the acceptance plan](docs/acceptance.md)
  and check Git status first. Keep changes small and easy to explain.
- Before each phase or fix, append the user's actual request verbatim as one
  numbered entry in [the prompt log](docs/ai-prompts.md). Use a fence longer
  than any in the message. Exclude secrets, personal details and private reasoning.
  Flag missing history or redactions. Never reconstruct unseen prompts.
- Preserve unrelated work. Keep the brief outside Git. Use fictional data and
  no real API keys. Do not push, publish or submit.
- Run relevant checks. Investigate failures and fix them within scope or report
  the blocker before advancing. Record only observed results.
- Commit coherent, tested milestones locally with specific messages. Stage only
  relevant files. Never manufacture history.
- At each handoff, list changed files, commands and results, outstanding manual
  checks, one design trade-off and one interview question.
