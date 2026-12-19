"""Writes apps.json, an AltStore-style source for LiveContainer.

Reads the newest stable YFMP release (published, not a draft, not a beta)
that has an iPhone build and lists it as the one version to install. Run by
.github/workflows/livecontainer-source.yml when a release is published.

Usage: python3 -I tool/livecontainer_source.py <releases.json> <Info.plist> <out.json>
"""

import json
import plistlib
import sys

REPO = "qa-p1/yfmp"
SOURCE_URL = f"https://raw.githubusercontent.com/{REPO}/livecontainer/apps.json"


def newest_with_ipa(releases):
    for r in releases:  # GitHub lists newest first.
        if r.get("draft") or r.get("prerelease"):
            continue
        for a in r.get("assets", []):
            if a["name"].endswith(".ipa"):
                return r, a
    return None, None


def main(releases_path, plist_path, out_path):
    with open(releases_path) as f:
        releases = json.load(f)
    release, ipa = newest_with_ipa(releases)
    if release is None:
        sys.exit("No stable release has an iPhone build yet")
    with open(plist_path, "rb") as f:
        info = plistlib.load(f)
    tag = release["tag_name"]
    source = {
        "name": "YFMP",
        "identifier": "io.github.qap1.yfmp.source",
        "sourceURL": SOURCE_URL,
        "apps": [
            {
                "name": "YFMP",
                "bundleIdentifier": info["CFBundleIdentifier"],
                "developerName": "qa-p1",
                "subtitle": "Music player",
                "localizedDescription": "YFMP music player.",
                "iconURL": f"https://raw.githubusercontent.com/{REPO}/{tag}/assets/icon/app.png",
                "versions": [
                    {
                        "version": tag.lstrip("vV"),
                        "buildVersion": str(info.get("CFBundleVersion", "")),
                        "date": release.get("published_at") or release["created_at"],
                        "localizedDescription": release.get("body") or "",
                        "downloadURL": ipa["browser_download_url"],
                        "size": ipa["size"],
                    }
                ],
            }
        ],
        "news": [],
    }
    with open(out_path, "w") as f:
        json.dump(source, f, indent=2)
        f.write("\n")


if __name__ == "__main__":
    main(*sys.argv[1:4])
