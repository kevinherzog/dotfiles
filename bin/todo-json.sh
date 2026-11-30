#!/usr/bin/env python3
# Parse the master TODO.md into JSON for the eww widget.
# Output: {"open": <int>, "tasks": [{"line","done","project","text"}, …]}
import json, re, os
FILE = os.environ.get("TODO_FILE", os.path.expanduser("~/.local/share/todo.md"))
_env = os.path.expanduser("~/.config/dots-private/private.env")
if os.path.exists(_env):
    for _l in open(_env, encoding="utf-8"):
        _m = re.match(r'\s*(?:export\s+)?TODO_FILE="?([^"\n]+)"?', _l)
        if _m: FILE = os.path.expandvars(_m.group(1))
tasks, project = [], ""
try:
    with open(FILE, encoding="utf-8") as f:
        for i, raw in enumerate(f, 1):
            line = raw.rstrip("\n")
            h = re.match(r'^\s*##\s+(.*)', line)
            if h:
                project = re.sub(r'\s*\(.*?\)\s*$', '', h.group(1)).strip()
                continue
            m = re.match(r'^\s*-\s*\[([ xX])\]\s*(.*)', line)
            if m:
                text = re.sub(r'\*\*(.*?)\*\*', r'\1', m.group(2)).replace('`', '')
                tasks.append({"line": i, "done": m.group(1).lower() == 'x',
                              "project": project, "text": text})
except FileNotFoundError:
    pass
# mark the first task of each project group (for sub-headers in the widget)
prev = None
for t in tasks:
    t["first"] = t["project"] != prev
    prev = t["project"]
print(json.dumps({"open": sum(1 for t in tasks if not t["done"]), "tasks": tasks},
                 ensure_ascii=False))
