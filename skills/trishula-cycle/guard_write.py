#!/usr/bin/env python3
"""TRISHULA guard write — atomic artifact writes with no-op and blocker guards.

Usage: guard_write.py <path> <upstream-or-'-'>   (content on stdin)

Guards:
  - target exists            -> no-op (cycles never rewrite history), exit 0
  - upstream missing         -> blocker, exit 3 (never fabricate input)
  - otherwise                -> write <path>.tmp then rename, exit 0
"""
import os, sys

def main():
    if len(sys.argv) != 3:
        sys.exit("usage: guard_write.py <path> <upstream-or-'-'>")
    path, upstream = sys.argv[1], sys.argv[2]
    if os.path.exists(path):
        print(f"guard: artifact-exists no-op ({path})")
        return 0
    if upstream != "-" and not os.path.exists(upstream):
        print(f"guard: BLOCKER - upstream missing ({upstream}); refusing to fabricate input")
        return 3
    os.makedirs(os.path.dirname(path) or ".", exist_ok=True)
    tmp = path + ".tmp"
    with open(tmp, "w") as f:  # mode preserved below
        f.write(sys.stdin.read())
    os.chmod(tmp, 0o600)
    os.rename(tmp, path)
    print(f"guard: wrote {os.path.getsize(path)} bytes atomically to {path}")
    return 0

if __name__ == "__main__":
    sys.exit(main())
