#!/usr/bin/env bash
# Gather the checkable facts for open pull requests against this list.
# Usage: pr_facts.sh [PR_NUMBER ...]      (no arguments = every open PR not opened by a bot)
# Read-only: it lists, diffs and fetches. It never comments, pushes, merges or closes.
set -u
UA="Mozilla/5.0 link-checker"
here=$(cd "$(dirname "$0")" && pwd)
readme=$(mktemp)
trap 'rm -f "$readme"' EXIT
git fetch -q origin master 2>/dev/null
git show origin/master:readme.md > "$readme"

if [ "$#" -gt 0 ]; then
  prs="$*"
else
  prs=$(gh pr list --state open --limit 200 --json number,author \
        --jq '[.[] | select(.author.is_bot | not) | .number] | sort | .[]')
fi

echo "## Open PRs by author (several from one author is worth a look)"
gh pr list --state open --limit 200 --json number,author \
  --jq 'group_by(.author.login)[] | "\(.[0].author.login): \([.[].number] | sort | map("#\(.)") | join(" "))"'
echo

for n in $prs; do
  echo "=================================================================="
  gh pr view "$n" --json number,title,author,createdAt,additions,deletions,mergeable,maintainerCanModify,body \
    --jq '"PR #\(.number): \(.title)\nauthor @\(.author.login) | opened \(.createdAt[:10]) | +\(.additions) -\(.deletions) | \(.mergeable) | maintainer can edit branch: \(.maintainerCanModify)\n--- what the author says (their claims, not verified)\n\(.body[:1200])"'
  diff=$(gh pr diff "$n")
  echo "--- lines added"
  printf '%s\n' "$diff" | grep '^+' | grep -v '^+++' | cut -c1-900
  echo "--- lines removed"
  printf '%s\n' "$diff" | grep '^-' | grep -v '^---' | cut -c1-300
  echo "--- section each added line lands in (found by the line above it in master's readme)"
  printf '%s\n' "$diff" | python3 -I "$here/section_of.py" "$readme"

  urls=$(printf '%s\n' "$diff" | grep '^+' | grep -v '^+++' \
         | grep -oE 'https?://[^] )"<>`]+' | sed -E 's/[.,;]+$//' | sort -u)
  echo "--- links added (HTTP status, where it ends up)"
  for u in $urls; do
    out=$(curl -sS -L -o /dev/null -m 25 -A "$UA" -w '%{http_code} %{url_effective}' "$u" 2>&1 | tail -1)
    echo "$out  <- $u" | cut -c1-260
  done
  echo "--- GitHub repositories linked"
  for r in $(printf '%s\n' "$urls" | grep -oE 'github\.com/[^/]+/[^/#?]+' | sed -E 's#github\.com/##; s/\.git$//' | sort -u); do
    gh api "repos/$r" --jq '"\(.full_name) | stars \(.stargazers_count) | created \(.created_at[:10]) | pushed \(.pushed_at[:10]) | license \(.license.spdx_id // "none") | archived \(.archived) | \(.description // "")"' 2>&1 \
      | sed "s#^#asked for $r -> #" | cut -c1-330
  done
  echo
done
