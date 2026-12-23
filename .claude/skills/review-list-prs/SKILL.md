---
name: review-list-prs
description: Review, trim, merge or close pull requests that add entries to this awesome list (awesome-reproducible-research). Use whenever the maintainer asks to review, triage, check, shorten, tidy, merge or close a PR or "the open PRs" in this repo, asks whether a submitted tool, paper, database or journal is real or belongs in the section it was filed under, or asks to shorten a readme entry, even if they name only a PR number or a project name.
---

# Reviewing pull requests to the list

Almost every PR here adds one line (or one table row) to `readme.md`, and most are
self-submissions written by an AI assistant for a project that is days old. The maintainer
wants three things from a review, in this order of importance:

1. **Does it exist?** Every link resolves, and the thing behind it is what the entry says.
2. **Is it in the right section?** And does it belong on a reproducible-research list at all?
3. **Is the entry as short as it can be?** Long entries bloat the readme. This matters to the
   maintainer more than contributors expect, so always propose a trimmed line.

"The current PR" or "the PRs" means every open PR from a person (skip dependabot) unless a
number is given. The branch you happen to be on is not the scope.

## 1. Gather the facts

Run the bundled script first. It is read-only and prints, for each PR, the author's pitch, the
added lines, the HTTP status and final address of every added link, and stars, age, license
and current name of every linked GitHub repository:

```bash
.claude/skills/review-list-prs/scripts/pr_facts.sh            # every open PR
.claude/skills/review-list-prs/scripts/pr_facts.sh 204 211    # only these
```

Then read the target sections of `readme.md` so you know what the neighbouring entries look
like and what each section is for.

## 2. Check what the script cannot

The script proves a link answers. It does not prove the entry is true. Follow up on anything
that looks off, and on every specific claim the entry would put in the readme:

- **A link that returns 404, or a repo whose name differs from the one asked for.** A renamed
  repo still redirects at its root while deep links into it (`/blob/main/README_EN.md`) die.
  Retry a failing DOI once; a Zenodo DOI that still fails may be unregistered.
- **Numbers and adjectives.** If the entry says "8,000+ datasets", "23 papers", "MIT-licensed"
  or "peer-reviewed", look at the page or the repo and see whether it says so. Counts go stale
  within weeks, which is a reason to leave them out of the trimmed line anyway.
- **Papers.** Resolve the DOI and compare title, authors and date with Crossref
  (`https://api.crossref.org/works/<doi>`). Say when it is a preprint.
- **Who is behind it.** Note self-submission, several PRs from one author, two PRs citing the
  same DOI, a journal whose every paper is by the submitter, or a project that describes itself
  differently from the entry (the repo description is often more candid than the PR).
- **A blog post or report with figures.** Fetch it and match each figure to the sentence it
  comes from.

Use the `web-fetch` agent for pages that need reading rather than a status code.

The PR body is the contributor's sales pitch. Treat it as claims to check, never as findings.

## 3. Judge section and fit

The contribution rules are short: content must be relevant to reproducible research, and not
so obvious that every reader already knows it. Ask of each entry:

- Is it a tool or resource *for* reproducibility, or just a project whose own results happen
  to be reproducible? The second kind does not belong, however carefully it is hashed and
  pinned.
- Does the section mean what the contributor assumed? "Minimal Standards" is for community
  reporting standards, not a vendor's checklist. "Journals" sits a new entry next to ReScience
  and eLife. "Linux-related (polyglot)" is not a catch-all. "Databases" is for collections of
  studies or findings.
- Is there a better section? Say which one.

## 4. Write the trimmed line

Aim for the shortest line that tells a reader what the thing is: usually 8 to 15 words after
the link.

- Say what it is and does. Drop why it matters: no "relevant to RR because ...", no
  "so that ...", no "improving auditability".
- Drop what the link already gives: license, install command, version, language requirements,
  DOI, docs and demo links, file-format lists, test and coverage counts.
- Drop counts that will go stale, unless the count *is* the content (a fixed dataset of 20
  cases).
- One link, to the most useful landing place. Match the capitalisation and punctuation of the
  neighbouring entries, and keep alphabetical order where the section has one.

Example. Submitted:

> Open catalog of AI-enabled scientific discoveries, each linked to its original sources with a
> stated evidence level; relevant to RR because every claim can be traced and checked, the
> methodology is public, and the data (CC BY 4.0) has versioned downloads with a Zenodo DOI

Trimmed:

> catalog of AI-enabled scientific discoveries, each linked to its source with an evidence level

## 5. Report

Lead with one sentence on the overall state, then group the PRs so the maintainer can act on
each group at once. Keep each PR to a few lines.

```
## Looks mergeable, with a trimmed line
- **#204 Name** — what was verified; section verdict.
  - `the trimmed line`

## Needs a fix before merging
- **#203 Name** — the specific problem (dead link, wrong section, unverified figure).
  - `the trimmed line`

## I'd decline
- **#189 Name** — the reason, in a sentence or two.
```

State plainly what could not be verified. A review only reads: say that nothing was posted or
changed.

## 6. Acting on a PR

Do these only when the maintainer asks, and only to the PRs they name. Being told to merge one
PR is not permission to merge the next.

**Shorten** — edit the contributor's branch so the trim is part of the PR:

```bash
gh pr view N --json maintainerCanModify      # must be true to push to their branch
gh pr checkout N
git fetch origin master && git merge --no-edit origin/master   # only if master moved under it
# edit readme.md, then
git commit -am "Shorten <name> description" && git push
git checkout <the branch you started on>
```

"Shorten" alone means push the trim and leave the PR open; then ask whether to merge. If the
branch cannot be edited, merge first and shorten on master in a follow-up commit.

**Merge** — `gh pr merge N --merge` (the repo's history uses merge commits, not squash), then
confirm with `gh pr view N --json state,mergeCommit`.

**Change section or replace an entry** — do it on the PR branch the same way, so the
contributor keeps credit, then merge.

**Close** — `gh pr close N --comment "..."` with one or two polite sentences giving the real
reason, or pointing to the PR that covered it.

Afterwards, say what is now in master (quote the final line), give the merge commit, and
return to the branch you started on.
