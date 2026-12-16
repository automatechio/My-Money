"""Publish only verified Android assets. No pushes to main or the feature branch."""
import hashlib
import json
import re
import subprocess
import tempfile
from pathlib import Path

REPO = "automatechio/My-Money"
ROOT = Path(__file__).resolve().parents[1]


def run(*args):
    return subprocess.check_output(args, cwd=ROOT, encoding="utf8").strip()


def check_access():
    remote = run("git", "remote", "get-url", "origin").removesuffix(".git")
    if remote not in (f"https://github.com/{REPO}", f"git@github.com:{REPO}"):
        raise ValueError("Unexpected origin. Refusing to publish.")
    run("gh", "api", "repos/" + REPO, "--jq", "select(.permissions.push == true) | .full_name") or _denied()


def _denied():
    raise PermissionError("GitHub release permission required")


def release_for(tag):
    rows = json.loads(run("gh", "release", "list", "-R", REPO, "--limit", "100",
                          "--json", "tagName,isDraft"))
    return next((r for r in rows if r["tagName"] == tag), None)


def publish(folder, tag, revision, notes, files, *, prerelease=False):
    if not re.fullmatch(r"v\d+\.\d+\.\d+(?:-rc\.\d+)?", tag):
        raise ValueError("Invalid tag")
    check_access()
    revision = run("git", "rev-parse", "--verify", revision + "^{commit}")
    existing = release_for(tag)
    if existing and not existing["isDraft"]:
        raise ValueError(f"{tag} already published")
    ref = f"refs/tags/{tag}"
    found = run("git", "ls-remote", "origin", ref, ref + "^{}")
    if not found:
        run("git", "push", "origin", revision + ":" + ref)
    elif found.splitlines()[-1].split()[0] != revision:
        raise ValueError("Remote tag points to another commit")
    if not existing:
        with tempfile.TemporaryDirectory() as tmp:
            body = Path(tmp) / "notes.md"
            body.write_text(notes + "\n\nAndroid · Rasīd\n\n"
                            "- ARM64 phones — app-arm64-v8a-release.apk\n"
                            "- Older ARM phones — app-armeabi-v7a-release.apk\n"
                            "- Emulator — app-x86_64-release.apk\n", encoding="utf8")
            run("gh", "release", "create", tag, "-R", REPO, "--verify-tag", "--draft",
                "--title", f"Rasīd {tag}", "--notes-file", str(body))
    # Resume an interrupted draft, never clobber assets on a published release.
    assets = [folder / name for name in files] + [folder / "SHA256SUMS.txt"]
    hashes = {**files, "SHA256SUMS.txt": hashlib.sha256(assets[-1].read_bytes()).hexdigest()}
    def uploaded():
        data = json.loads(run("gh", "release", "view", tag, "-R", REPO, "--json", "assets,isDraft"))
        if not data["isDraft"]:
            raise ValueError("Release already public")
        return {item["name"]:item.get("digest") for item in data["assets"]}
    previous = uploaded()
    for path in assets:
        if previous.get(path.name) != "sha256:" + hashes[path.name].lower():
            print("Uploading", path.name, flush=True)
            run("gh", "release", "upload", tag, "-R", REPO, str(path), "--clobber")
    if uploaded() != {k:"sha256:"+v.lower() for k,v in hashes.items()}:
        raise ValueError("GitHub assets mismatch. Release remains in draft.")
    flags = ["--prerelease", "--latest=false"] if prerelease else ["--latest"]
    run("gh", "release", "edit", tag, "-R", REPO, "--draft=false", *flags)
    print(f"https://github.com/{REPO}/releases/tag/{tag}", flush=True)
