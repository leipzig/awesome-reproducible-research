"""Read a unified diff on stdin; print the readme section each group of added lines lands in.

The section is found from the unchanged line just above the addition, looked up in
master's readme, so it stays right even when the PR branch is behind master. When that
line is not unique (table markup), the copy nearest the diff's own line number is used.
"""
import re
import sys

readme = open(sys.argv[1], encoding="utf-8").read().split("\n")


def section_at(i):
    heading = sub = None
    for j in range(min(i, len(readme) - 1), -1, -1):
        line = readme[j]
        if sub is None and line.startswith("- ") and not line.startswith("- ["):
            sub = line[2:].strip()
        if line.startswith("## ") or line.startswith("### "):
            heading = line.lstrip("# ").strip()
            break
    return " > ".join(x for x in (heading, sub) if x) or "(top of file)"


def place(prev, old_no):
    if prev is None:
        return section_at(old_no) + "  (approximate: placed by line number)"
    hits = [i for i, l in enumerate(readme) if l == prev]
    if not hits:
        return section_at(old_no) + "  (approximate: placed by line number)"
    return section_at(min(hits, key=lambda i: abs(i - old_no)))


groups = []  # [section, count, first added text]
prev, old_no, run = None, 0, None
for raw in sys.stdin.read().split("\n"):
    m = re.match(r"@@ -(\d+)", raw)
    if m:
        old_no, prev, run = int(m.group(1)) - 1, None, None
    elif raw.startswith("+++") or raw.startswith("---"):
        continue
    elif raw.startswith("+"):
        if run is None:
            run = [place(prev, old_no - 1), 0, ""]
            groups.append(run)
        run[1] += 1
        if not run[2].strip("<>/ trdp\t"):
            run[2] = raw[1:].strip()
    elif raw.startswith(" "):
        prev, run = raw[1:], None
        old_no += 1
    elif raw.startswith("-"):
        old_no += 1

for section, count, text in groups:
    print("%s  <-  %d line(s): %s" % (section, count, text[:70]))
