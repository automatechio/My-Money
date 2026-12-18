"""Build and verify a personal Android update from a clean source snapshot."""
import argparse
import datetime
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import sys

sys.dont_write_bytecode = True
import github_release as github

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT.parent / "Releases"
CERT = "3d03564717b897f933a3210b20afbad8af256642e72abba261ab43e62fc21d6a"
APP = "com.rasid.rasid"
ABIS = {"armeabi-v7a": 1000, "arm64-v8a": 2000, "x86_64": 4000}


def output(*args):
    return subprocess.check_output(args, encoding="utf8", errors="replace", cwd=ROOT)


def verify(apk, tools, version, code):
    java = Path(os.environ["JAVA_HOME"]) / "bin/java.exe"
    info = output(java, "-jar", tools / "lib/apksigner.jar", "verify", "--print-certs", apk)
    hashes = re.findall(r"certificate SHA-256 digest: ([a-f0-9]+)", info)
    if hashes != [CERT]:
        raise ValueError(f"Unexpected signing key: {apk.name}")
    data = output(tools / "aapt.exe", "dump", "badging", apk)
    if f"package: name='{APP}' versionCode='{code}' versionName='{version}'" not in data:
        raise ValueError(f"Package or version mismatch: {data.splitlines()[0]}")
    with apk.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest().upper()


def android_tools():
    local = (ROOT/"android/local.properties").read_text(encoding="utf8")
    sdk = Path(re.search(r"(?m)^sdk.dir=(.+)$",local)[1].replace("\\\\","\\").replace("\\:",":"))
    tools = max((p for p in (sdk/"build-tools").iterdir() if re.fullmatch(r"\d+\.\d+\.\d+",p.name)),key=lambda p:tuple(map(int,p.name.split("."))))
    os.environ.setdefault("JAVA_HOME",r"C:\Program Files\Android\Android Studio\jbr")
    return tools


def next_version(versions):
    major, minor, patch = max(versions)
    return "1.1.0" if (major, minor, patch) < (1, 1, 0) else f"{major}.{minor}.{patch+1}"


def apk_name(version, abi):
    # 1.0.9 resolves this exact name when installing the transition release.
    brand = "Rasid" if tuple(map(int, version.split("."))) <= (1, 1, 0) else "Rasidy"
    return f"{brand}-{version}-Android-{abi}.apk"


def publish_verified(folder, tools, legacy=False):
    data = json.loads((folder/"release.json").read_text(encoding="utf8"))
    if folder.name != "v"+data["version"] or data["workingTreeChanged"]:
        raise ValueError("Release must be from a clean commit")
    files = {}
    for abi, offset in ABIS.items():
        name = apk_name(data['version'],abi)
        if name not in data['sha256']:
            name = f"app-{abi}-release.apk"
        files[name] = verify(folder/name, tools, data["version"], offset+data["build"])
    checksums = "".join(f"{v}  {k}\n" for k,v in files.items())
    if files != data["sha256"] or (folder/"SHA256SUMS.txt").read_text() != checksums:
        raise ValueError("Checksum mismatch")
    revision = data.get("releaseCommit")
    if not revision:
        raise ValueError("Missing version commit")
    if output("git", "rev-parse", revision+"^").strip()!=data["commit"]:
        raise ValueError("Unexpected release parent")
    github.publish(folder, folder.name, revision, data["notes"], files, legacy=legacy)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--notes", help="Short description of the changes")
    modes = parser.add_mutually_exclusive_group()
    modes.add_argument("--prepare", action="store_true", help="Build from a clean commit and commit version for later publication")
    modes.add_argument("--local-only", action="store_true", help="Build offline without publishing")
    modes.add_argument("--resume", metavar="vX.Y.Z", help="Retry publishing an already built signed version")
    parser.add_argument("--legacy", action="store_true", help="Publish additional app-*-release.apk aliases")
    args = parser.parse_args()
    if not args.local_only and not args.prepare:
        github.check_access()
    if args.resume:
        if not re.fullmatch(r"v\d+\.\d+\.\d+", args.resume):
            parser.error("Use --resume vX.Y.Z")
        publish_verified(OUT / args.resume, android_tools(), args.legacy)
        return
    if not args.local_only and output("git","status","--porcelain").strip():
        parser.error("Commit changes first for a reproducible public release, or use --local-only.")
    pub = ROOT / "pubspec.yaml"
    original = pub.read_text(encoding="utf8")
    pattern = r"(?m)^version: (\d+\.\d+\.\d+)\+(\d+)$"
    current, number = re.search(pattern, original).groups()
    versions = [tuple(map(int, current.split(".")))]
    builds = [2, int(number)]
    OUT.mkdir(exist_ok=True)
    for folder in OUT.glob("v*"):
        if not folder.is_dir():
            continue
        if re.fullmatch(r"v\d+\.\d+\.\d+", folder.name):
            versions.append(tuple(map(int, folder.name[1:].split("."))))
            builds.append(json.loads((folder / "release.json").read_text(encoding="utf8"))["build"])
    version = next_version(versions)
    build = max(builds)+1
    target = OUT / ("v"+version)
    print(f"Building {version}+{build}", flush=True)
    if target.exists() or build >= 1000:
        raise ValueError("Check existing version or split APK code range")
    keys = Path.home()/".rasid"
    for name in ["rasid.p12", "signing.txt"]:
        if not (keys/name).is_file():
            raise FileNotFoundError(keys/name)
    tools = android_tools()
    if not args.local_only and not args.prepare and github.release_for(target.name):
        raise ValueError("Release exists. Use --resume to finish a draft.")
    flutter = shutil.which("flutter")
    revision = output("git","rev-parse","HEAD").strip()
    dirty = bool(output("git","status","--porcelain").strip())
    notes = args.notes or output("git","log","-1","--format=%s").strip()
    updated = re.sub(pattern, f"version: {version}+{build}",original)
    with tempfile.TemporaryDirectory(prefix="rasid-build-",ignore_cleanup_errors=True) as tmp:
        stage = Path(tmp)
        for name in ["lib","test","assets","android"]:
            shutil.copytree(ROOT/name,stage/name,ignore=shutil.ignore_patterns(".gradle","build",".kotlin","*.jks","*.p12","key.properties"))
        for name in ["pubspec.lock","analysis_options.yaml"]:
            shutil.copy2(ROOT/name,stage/name)
        (stage/"pubspec.yaml").write_text(updated,encoding="utf8")
        for command in [["pub","get","--offline","--enforce-lockfile"],["analyze","--no-pub"],["test","--no-pub","--concurrency=3","-r","expanded"],["build","apk","--no-pub","--release","--split-per-abi"]]:
            subprocess.run([flutter,*command],cwd=stage,check=True)
        with tempfile.TemporaryDirectory(dir=OUT,prefix=".pending-") as temp:
            dest=Path(temp)/target.name
            dest.mkdir()
            files={}
            for abi,offset in ABIS.items():
                name=apk_name(version,abi)
                apk=dest/name
                shutil.copy2(stage/"build/app/outputs/flutter-apk"/f"app-{abi}-release.apk",apk)
                files[name]=verify(apk,tools,version,offset+build)
            date=datetime.datetime.now().astimezone().isoformat(timespec="seconds")
            metadata=dict(version=version,build=build,date=date,notes=notes,package=APP,certificate= CERT,commit=revision,workingTreeChanged=dirty,sha256=files)
            github.write_manifest(dest, target.name, notes, files)
            (dest/"release.json").write_text(json.dumps(metadata,indent=2,ensure_ascii=False),encoding="utf8")
            (dest/"SHA256SUMS.txt").write_text("".join(f"{h}  {n}\n" for n,h in files.items()),encoding="ascii")
            (dest/"RELEASE.md").write_text(f"# Rasidy {version}  ·  {build}\n\n{date}\n\n{notes}\n\nAndroid · {APP}\n\n- ARM64: {apk_name(version, 'arm64-v8a')}\n- ARMv7: {apk_name(version, 'armeabi-v7a')}\n- Emulator: {apk_name(version, 'x86_64')}\n\nSource: {revision} (local changes: {dirty})\n\nAnalysis, tests and signature checks passed.\n",encoding="utf8")
            if pub.read_text(encoding="utf8")!=original:
                raise RuntimeError("Version changed during build")
            dest.rename(target)
            pub.write_text(updated,encoding="utf8")
    print(target, flush=True)
    if not args.local_only:
        if output("git","rev-parse","HEAD").strip() != revision:
            raise RuntimeError("HEAD changed while building. Review the local release.")
        output("git","commit","--only","-m",f"Release {target.name}","--","pubspec.yaml")
        metadata["releaseCommit"] = output("git","rev-parse","HEAD").strip()
        (target/"release.json").write_text(json.dumps(metadata,indent=2,ensure_ascii=False),encoding="utf8")
        print(f"To retry publication: release.cmd --resume {target.name}",flush=True)
        if not args.prepare:
            publish_verified(target,tools,args.legacy)


if __name__=="__main__":
    main()
