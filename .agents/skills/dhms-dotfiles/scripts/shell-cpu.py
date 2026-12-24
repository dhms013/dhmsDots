#!/usr/bin/env python3
"""Measure idle CPU of the running quickshell and the commands it spawns.

Usage: shell-cpu.py [seconds]   (default 60; let a restarted shell settle first)
Read-only. Reports own CPU, reaped-child CPU, and direct children by command.
"""
import collections
import os
import subprocess
import sys
import time

pid = subprocess.run(["pgrep", "-xo", "quickshell"], capture_output=True, text=True).stdout.strip()
if not pid:
    sys.exit("quickshell is not running")
hz = os.sysconf("SC_CLK_TCK")
duration = int(sys.argv[1]) if len(sys.argv) > 1 else 60


def cpu():
    fields = open(f"/proc/{pid}/stat").read().rsplit(")", 1)[1].split()
    return [int(x) / hz for x in fields[11:15]]  # utime stime cutime cstime


before, seen, start = cpu(), {}, time.time()
while time.time() - start < duration:
    for task in os.listdir(f"/proc/{pid}/task"):
        try:
            children = open(f"/proc/{pid}/task/{task}/children").read().split()
        except OSError:
            continue
        for child in children:
            try:
                cmd = open(f"/proc/{child}/cmdline").read().replace("\0", " ")[:100]
            except OSError:
                continue
            if cmd:
                seen[child] = cmd
    time.sleep(0.003)

delta = [b - a for a, b in zip(before, cpu())]
per_min = 60 / duration
print(f"pid {pid}  load {os.getloadavg()}")
print(f"self {(delta[0] + delta[1]) * per_min:.2f} s/min  children {(delta[2] + delta[3]) * per_min:.2f} s/min  "
      f"total {sum(delta) / duration * 100:.1f}% of one core")
for cmd, n in collections.Counter(seen.values()).most_common():
    print(f"{n * per_min:7.1f}/min  {cmd}")
