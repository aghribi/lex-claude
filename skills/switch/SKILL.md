---
name: switch
description: Move this session to another Claude account (usage limit hit, or the user asks). Use when the user says "/switch <alias>". Lists the accounts when no alias is given.
argument-hint: "<alias>"
disable-model-invocation: true
---

Run exactly one command, then end the turn with one line.

- No alias given: run `ag account list` and show it. Stop.
- Alias given: run `ag switch <alias>`. Reply with its output line and nothing else. Run no other tool after it: the session is stopped once this turn ends and resumes in the same tab on that account.
