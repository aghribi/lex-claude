---
name: ag-tracker
description: Keep a project tracker, the high-level plan with actions by status (done, in progress, to do, waiting) and the questions raised, as a private Artifact page with its source in <project>/_journal/trackers/ and a markdown mirror in the project wiki. Use when the user asks for a plan or status page, "a tracker", "what is done and what is left", "keep the questions", or when an action changes status in a project that has a tracker.
argument-hint: "[new <name>] | update | show"
---

One tracker per project or per workstream the user names. It is the view for "where are we": the plan file keeps the criteria, the logbook (`ag-logbook`) keeps the daily record, the journal (`ag journal`) keeps STATUS and results. The tracker links to them and does not copy them.

Request: $ARGUMENTS

## Where

- Source: `<project>/_journal/trackers/<name>.html` (`ag journal root` gives the project folder). Kept with the project so any later session can republish it.
- Published: Artifact (private). Its URL goes in the first line of the source file as an HTML comment, and in `STATUS.md` under Now.
- Mirror: `tracker.md` in the project wiki (see `ag-logbook` for the wiki clone), generated from the source, never edited by hand: `python3 ~/.claude/skills/ag-tracker/scripts/tracker_md.py <source.html> <wiki>/tracker.md` (prints the counts taken from the rows). The Artifact is private; the mirror is the retrievable copy.
- Shared page (when the user wants colleagues to follow it): GitLab Pages of the project repository. `python3 ~/.claude/skills/ag-tracker/scripts/tracker_page.py <source.html> <repo>/public/index.html` adds the document skeleton; a `pages` job in `.gitlab-ci.yml` publishes `public/` (rule: changes under `public/`). gitlab.cern.ch serves it at the URL that `glab api projects/<id>/pages` returns; `pages_access_level` private means project members only, so ask before setting it to enabled (public with a public project). gitlab.cern.ch serves nothing on pages.cern.ch (403) until the site is registered on a custom domain in the CERN Web Services portal, a step for the user. GitHub alternative (repo mirrored there): `public/` of the branch as a one-commit `gh-pages` branch, `c=$(git commit-tree $(git rev-parse <branch>:public) -m "Tracker page"); git push github "${c}:refs/heads/gh-pages" --force` (braces: zsh reads `$c:r` as a modifier), Pages source `gh-pages` root (`gh api -X POST repos/<owner>/<repo>/pages -f "source[branch]=gh-pages" -f "source[path]=/"`), served at `https://<owner>.github.io/<repo>/`. Write the source for that reader: neutral wording ("user decision", the person's name, never "your call"). Content for the private Artifact only (private links, an evidence board, internal ids) goes in `<tr class="private">` rows or `<span class="private">` spans (no nested span inside); `tracker_page.py` and `tracker_md.py` drop them, since the Pages site and the wiki of a public project are public.
- Scope: the whole project or release, not the current session. Build it from the plan file, the known-issues list, tags and log, `RESULTS.md`, `STATUS.md` and the session notes; a tracker that shows only today's slice is incomplete.

## Content

1. Header: project, branch or version, one line on what the tracker covers, links (plan file, evidence board, wiki log). Counts per status.
2. Workstreams (letters A, B, ...): one line of goal, then a table `Status | Action | Evidence`. Status is one of done, in progress, to do, waiting (on someone named: "from you", a partner). Evidence: commit, job ids, board entry, file. An action is one verb phrase with its number when it has one.
3. Questions raised: numbered, one line each with its state (open, answered with the pointer, by design to confirm, your call). An answered question stays, marked answered, so the trail survives.
4. Footer: last update date and what moved.

Status counts must match the rows (count them, do not estimate). No invented progress: an action is done when its evidence exists.

## Steps

- **New**: write the source from the page contract of the Artifact tool (quickstart first, plain page, theme tokens, status chips), publish with an icon, put the URL in the source and in `STATUS.md`, write `tracker.md` in the wiki, commit and push the wiki.
- **Update** (after each status change, result or new question): edit the source rows (counts are computed from them), republish with the same file path (or the URL from the source when the session changed), regenerate `tracker.md` and commit the wiki, regenerate `public/index.html` and commit it alone when the project has the shared page. Report one line: what moved.
- **Show**: print the open items and open questions from the source.
