#!/usr/bin/env python3
"""Lets a monkey use the whole yfmp, on Linux and without a screen. See main.dart beside this.

    flutter build linux --debug -t tool/monkey/main.dart
    tool/monkey/run.py [--ways 1-4] [--seconds 60]
"""

import argparse
import os
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor

p = argparse.ArgumentParser()
p.add_argument("--app", default="build/linux/x64/debug/bundle/yfmp")
p.add_argument("--ways", default="1-4")
p.add_argument("--seconds", type=int, default=60)
a = p.parse_args()
first, last = (int(x) for x in (a.ways + "-" + a.ways).split("-")[:2])


def go(way):
    home = tempfile.mkdtemp(prefix="monkey")
    env = dict(os.environ, HOME=home, XDG_DATA_HOME=f"{home}/data", XDG_CACHE_HOME=f"{home}/cache", XDG_CONFIG_HOME=f"{home}/config")
    env.update(YFMP_AUDIO_OUT="null", MONKEY=str(way), LONG=str(a.seconds), WIDE="1" if way % 3 == 0 else "0", LIBGL_ALWAYS_SOFTWARE="1")
    # Impeller ends in the software that stands in for a graphics card here.
    env.update(FLUTTER_ENGINE_SWITCHES="1", FLUTTER_ENGINE_SWITCH_1="enable-impeller=false")
    try:
        r = subprocess.run(["dbus-run-session", "--", "xvfb-run", "-a", "-s", "-screen 0 1400x900x24", a.app], env=env, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, timeout=a.seconds + 60, errors="replace")
        out, code = r.stdout, r.returncode
    except subprocess.TimeoutExpired as e:
        out, code = (e.stdout or b"").decode(errors="replace") + "\n!! yfmp stands still: it did not end", 1
    with open(f"{home}/out.txt", "w", encoding="utf-8") as f:
        f.write(out)
    said = [x for x in out.splitlines() if x.startswith(("!!", "way "))]
    return way, code, said or [f"!! yfmp ended by itself with {code}"] + out.splitlines()[-15:], home


with ThreadPoolExecutor(3) as pool:
    done = list(pool.map(go, range(first, last + 1)))
for way, code, said, home in done:
    print(f"== {way}: {'fine' if code == 0 else 'NOT FINE'} ({home}/out.txt)")
    print("\n".join(said))
sys.exit(any(code for _, code, _, _ in done))
