#!/usr/bin/env python3
"""Does the music come back? yfmp plays on an iPhone of the simulator, and another app takes its sound, the way reels do.

    tool/phone/sound.py <Runner.app> [--long 45]
"""

import json
import math
import os
import plistlib
import struct
import subprocess
import sys
import tempfile
import time
import wave

APP, OTHER = "io.github.qap1.yfmp", "io.github.qap1.reel"
HERE = os.path.dirname(os.path.abspath(__file__))


def sh(*a, **k):
    return subprocess.run(a, check=True, capture_output=True, text=True, **k).stdout.strip()


def reel():
    d = os.path.join(tempfile.mkdtemp(), "Reel.app")
    os.mkdir(d)
    sdk = sh("xcrun", "-sdk", "iphonesimulator", "--show-sdk-path")
    sh("xcrun", "-sdk", "iphonesimulator", "swiftc", "-parse-as-library", "-sdk", sdk, "-target", f"{os.uname().machine}-apple-ios16.0-simulator", f"{HERE}/reel.swift", "-o", f"{d}/Reel")
    with open(f"{d}/Info.plist", "wb") as f:
        plistlib.dump({"CFBundleIdentifier": OTHER, "CFBundleExecutable": "Reel", "CFBundleName": "Reel", "CFBundlePackageType": "APPL", "CFBundleVersion": "1", "CFBundleShortVersionString": "1", "MinimumOSVersion": "16.0", "UILaunchScreen": {}}, f)
    with wave.open(f"{d}/reel.wav", "wb") as w:
        w.setparams((1, 2, 22050, 0, "NONE", ""))
        w.writeframes(b"".join(struct.pack("<h", int(3000 * math.sin(i * 880 * 2 * math.pi / 22050))) for i in range(22050)))
    return d


phones = json.loads(sh("xcrun", "simctl", "list", "devices", "available", "-j"))["devices"]
phone = [d["udid"] for v in phones.values() for d in v if "iPhone" in d["name"]][-1]
subprocess.run(["xcrun", "simctl", "boot", phone], check=False)
sh("xcrun", "simctl", "bootstatus", phone, "-b")
sim = lambda what, *a, **k: sh("xcrun", "simctl", what, phone, *a, **k)
sim("install", sys.argv[1])
sim("install", reel())
bad = []


def lines():
    with open(LOG, encoding="utf-8") as f:
        return [json.loads(x) for x in f if x.endswith("\n")]


def wrote(*words):
    """The lines of yfmp's own log with one of these words."""
    root = os.path.dirname(os.path.dirname(os.path.dirname(LOG)))
    logs = [os.path.join(d, "yfmp.log") for d, _, f in os.walk(root) if "yfmp.log" in f]
    return [x for p in logs for x in open(p, encoding="utf-8", errors="replace") if any(w in x for w in words)]


def moved(seconds):
    """How far the song went in that time, in seconds, and what yfmp said last."""
    a = [x for x in lines() if "at" in x]
    time.sleep(seconds)
    b = [x for x in lines() if "at" in x]
    if len(b) == len(a):
        return 0.0, {**b[-1], "asleep": True}
    return (b[-1]["at"] - a[-1]["at"]) / 1000, b[-1]


def comes_back(name, within=15, needed=True):
    began = time.monotonic()
    while time.monotonic() - began < within:
        far, now = moved(2)
        if far > 1:
            print(f"OK   {name}: goes on {time.monotonic() - began - 2:.0f} s after it")
            return True
    print(f"{'BAD ' if needed else '    '} {name}: did not come back, {now}")
    if needed:
        bad.append(name)
    return False


for fade in ("0", "6"):
    subprocess.run(["xcrun", "simctl", "terminate", phone, APP], check=False, capture_output=True)
    sim("launch", APP, env=dict(os.environ, SIMCTL_CHILD_CROSSFADE=fade))
    LOG = os.path.join(sim("get_app_container", APP, "data"), "tmp", "sound", "log.txt")
    end, began = time.monotonic() + 90, time.time() * 1000
    while not (os.path.exists(LOG) and any(x.get("skipped") and x["t"] > began for x in lines())):
        if time.monotonic() > end:
            sys.exit(f"yfmp did not begin: {os.path.exists(LOG) and lines()[-3:]}")
        time.sleep(1)
    if not comes_back(f"crossfade {fade}, 20 quick skips", 8, needed=False):
        # mpv finds no sound output on the simulator. What can be seen without one: the song waits, and is tried again and again.
        a, before = lines()[-1], len(wrote("goes on after an interruption"))
        time.sleep(20)
        b = lines()
        # A try takes a tenth of a second, too short for the four looks a second.
        tried = len(wrote("goes on after an interruption")) - before
        ok = b[-1].get("song") == a.get("song") == "Song 20" and tried >= 3
        print(f"{'OK  ' if ok else 'BAD '} crossfade {fade}: no sound output here, {b[-1].get('song')} waits and was tried {tried} times")
        if not ok:
            bad.append(f"crossfade {fade}: the song did not wait")
        continue
    now = lines()
    print(f"     shows {now[-1].get('song')}, the longest stop of the app was {max(x.get('stuck', 0) for x in now)} ms")
    for name, polite, seconds in (("a reel whose app is closed", None, 7), ("a reel that ends", 7, 9), ("many reels, much later", int(sys.argv[sys.argv.index("--long") + 1]) if "--long" in sys.argv else 45, None)):
        if fade == "6" and seconds is None:
            continue
        sim("launch", OTHER, *(["--polite", str(polite)] if polite else []))
        time.sleep(3)
        far, now = moved(2.5)
        print(f"     during it: moved {far:.1f} s, {now}")
        if far > 0.5:
            bad.append(f"{name}: yfmp went on over it")
            print("BAD  yfmp went on over it")
        time.sleep((seconds or polite + 1) - 5.5)
        if not polite:
            sim("terminate", OTHER)
        comes_back(f"crossfade {fade}, {name}")
        subprocess.run(["xcrun", "simctl", "terminate", phone, OTHER], check=False, capture_output=True)
said = wrote("/sound ", "/playback ", "/deck ", "/boot ")
print("What yfmp wrote:\n" + "".join(said[:60] + ["...\n"] + said[60:][-60:]))
if bad:
    sys.exit("BAD: " + "; ".join(bad))
