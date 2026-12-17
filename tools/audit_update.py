"""Offline audit of two existing releases. Never builds, uploads or signs."""
import argparse
import json
import re
import sys
import zipfile

sys.dont_write_bytecode = True
import release


def audit(version, tools):
    if not re.fullmatch(r"v[0-9]+\.[0-9]+\.[0-9]+", version):
        raise ValueError("Expected vX.Y.Z")
    folder = release.OUT / version
    metadata = json.loads((folder / "release.json").read_text(encoding="utf8"))
    if (metadata["version"] != version[1:] or metadata["package"] != release.APP
            or metadata["certificate"] != release.CERT):
        raise ValueError("Unexpected release identity")
    lines = (folder / "SHA256SUMS.txt").read_text().splitlines()
    for abi, offset in release.ABIS.items():
        apk = folder / release.apk_name(version[1:], abi)
        if apk.name not in metadata["sha256"]:
            apk = folder / f"app-{abi}-release.apk"
        code = offset + metadata["build"]
        digest = release.verify(apk, tools, version[1:], code)
        if digest != metadata["sha256"][apk.name] or f"{digest}  {apk.name}" not in lines:
            raise ValueError(f"Hash mismatch for {apk.name}")
        with zipfile.ZipFile(apk) as archive:
            if f"lib/{abi}/libapp.so" not in archive.namelist():
                raise ValueError(f"Wrong architecture in {apk.name}")
        print(version, abi, code, "verified")
    return metadata["build"]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("previous")
    parser.add_argument("candidate")
    args = parser.parse_args()
    tools = release.android_tools()
    previous = audit(args.previous, tools)
    candidate = audit(args.candidate, tools)
    if candidate <= previous:
        raise ValueError("Build number did not increase")
    if tuple(map(int, args.candidate[1:].split("."))) <= tuple(map(int, args.previous[1:].split("."))):
        raise ValueError("Version did not increase")


if __name__ == "__main__":
    main()
