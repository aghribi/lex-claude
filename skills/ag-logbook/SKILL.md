---
name: ag-logbook
description: Keep the project's work logbook, one page per working day, in the code host's project wiki (GitLab or GitHub, cloned locally next to the code) or in <project>/_journal/log/ when there is no wiki. Use when a result lands, a run finishes, a decision is taken, at the end of a work block, or when the user says "log this", "logbook", "update the log", "write today's log".
argument-hint: "[what to log] | init | show [date]"
---

The logbook answers "what was done on day D, what came out, where is the evidence". It complements the project journal (`ag journal`): `STATUS.md` is the present state, `RESULTS.md` the numbered results, `sessions/` one note per session. The logbook is per day, across sessions, and readable by the team.

Request: $ARGUMENTS

## Where

1. **Wiki of the project's code repository** (preferred). The wiki is a git repository: clone it once per site next to the code clone, `<repo>.wiki/` (sibling folder, never inside the code working tree), then edit, commit, push.
   - GitLab: `ssh://git@<host>[:port]/<group>/<project>.wiki.git`. GitHub: `git@github.com:<owner>/<repo>.wiki.git`.
   - Wiki disabled: ask before enabling it (it changes a shared project setting). GitLab: `glab api -X PUT projects/<id> -f wiki_access_level=enabled`; use the numeric id (`glab repo view -F json`), the url-encoded path can 404. The wiki repository exists only after a first page: create `home` through the API (`glab api -X POST projects/<id>/wikis -f title=home -f format=markdown -f content=...`), then clone.
   - Check the project visibility first. A public project has a public wiki: write accordingly.
2. **No code host wiki:** `<project>/_journal/log/` (create it next to `STATUS.md`).

## Layout

```
home.md                 what the wiki holds, links to log/index and reports/index
log/index.md            one line per day, newest first: date + 5 to 10 words
log/<YYYY-MM-DD>.md     the day's page
reports/index.md        reports, with where their sources live
tracker.md              mirror of the project tracker (ag-tracker), when there is one
```

## A day page

```
# 2026-11-29

Branch / version and the plan file that holds the criteria.

## <workstream>
- <what ran>: <result with numbers, units, uncertainty or seed count>. <verdict against the criterion written before>. <evidence: commit, job ids, figure or board entry>.
```

- One bullet per action or result. Numbers with units; a verdict names its criterion; a spec change after results is written as a new analysis.
- Evidence on every result line: commit SHA, job ids with the site, figure path or board entry, file path.
- Decisions by the user: one line, attributed ("user approved ..."), no quotes of private messages beyond that.
- Open questions at the end, one line each.
- Facts only. No backstory, no plans copied from the plan file (link it), no machine state that changes by itself ("running now": name the job id and where to check).
- Public wiki: no credentials, tokens, personal data, internal hostnames beyond what the repository already shows.

## Steps

1. `git -C <wiki clone> pull` (create the clone if missing, see Where).
2. Today's page exists: append to its workstream section. Otherwise create it and add its line at the top of `log/index.md`.
3. Commit (`Work log: <date>, <topic>`) and push. A push that fails: report it, keep the commit, retry at the next entry.
4. Report one line: the page and the commit.

`show [date]`: print the page (default today). `init`: set up the wiki or `_journal/log/` as above, with `home.md`, `log/index.md`, `reports/index.md`.
