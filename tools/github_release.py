"""Publish only verified Android assets. No pushes to main or the feature branch."""
import hashlib
import json
import re
import shutil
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


def write_manifest(folder, tag, notes, files):
    """Public subset of release metadata, generated only from verified APKs."""
    assets = []
    for name, checksum in sorted(files.items()):
        if not name.endswith(".apk"):
            continue
        size = (folder / name).stat().st_size
        if not 0 < size <= 150_000_000 or not re.fullmatch("[0-9a-fA-F]{64}", checksum):
            raise ValueError("Invalid update asset")
        assets.append(dict(state="uploaded", size=size, digest="sha256:" + checksum.lower(),
                           browser_download_url=f"https://github.com/{REPO}/releases/download/{tag}/{name}"))
    if not assets:
        raise ValueError("No Android update assets")
    data = dict(schema=1, tag_name=tag, body=notes[:4000], draft=False,
                prerelease="-" in tag, assets=assets)
    path = folder / "update.json"
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2), encoding="utf8")
    return path


def publish(folder, tag, revision, notes, files, *, prerelease=False, legacy=False):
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
    names = [n for n in files if n.endswith(".apk")]
    if not existing:
        with tempfile.TemporaryDirectory() as tmp:
            body = Path(tmp) / "notes.md"
            body.write_text(notes + "\n\nAndroid · Rasidy\n\n" +
                            "".join(f"- {n}\n" for n in names), encoding="utf8")
            run("gh", "release", "create", tag, "-R", REPO, "--verify-tag", "--draft",
                "--title", f"Rasidy {tag}", "--notes-file", str(body))
    # Resume an interrupted draft, never clobber assets on a published release.
    assets = [folder / name for name in files] + [folder / "SHA256SUMS.txt"]
    manifest = write_manifest(folder, tag, notes, files)
    assets.append(manifest)
    # Older installed versions request these exact URLs.
    files = dict(files)
    for abi in (("arm64-v8a", "armeabi-v7a", "x86_64") if legacy else ()):
        modern = next((n for n in files if n.endswith(f"-Android-{abi}.apk")), None)
        if modern:
            alias = f"app-{abi}-release.apk"
            compat = folder / "compat"
            compat.mkdir(exist_ok=True)
            shutil.copyfile(folder / modern, compat / alias)
            assets.append(compat / alias)
            files[alias] = files[modern]
    hashes = {**files, "SHA256SUMS.txt": hashlib.sha256((folder / "SHA256SUMS.txt").read_bytes()).hexdigest()}
    hashes[manifest.name] = hashlib.sha256(manifest.read_bytes()).hexdigest()
    def uploaded():
        data = json.loads(run("gh", "release", "view", tag, "-R", REPO, "--json", "assets,isDraft"))
        if not data["isDraft"]:
            raise ValueError("Release already public")
        return {item["name"]:item.get("digest") for item in data["assets"]}
    previous = uploaded()
    if previous.keys() - hashes.keys():
        raise ValueError("Extra draft assets. Resume with the original Legacy compatibility setting.")
    for path in assets:
        if previous.get(path.name) != "sha256:" + hashes[path.name].lower():
            print("Uploading", path.name, flush=True)
            run("gh", "release", "upload", tag, "-R", REPO, str(path), "--clobber")
    if uploaded() != {k:"sha256:"+v.lower() for k,v in hashes.items()}:
        raise ValueError("GitHub assets mismatch. Release remains in draft.")
    flags = ["--prerelease", "--latest=false"] if prerelease else ["--latest"]
    run("gh", "release", "edit", tag, "-R", REPO, "--draft=false", *flags)
    print(f"https://github.com/{REPO}/releases/tag/{tag}", flush=True)
