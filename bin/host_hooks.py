import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
from urllib.parse import unquote, urlparse


def host_config(source, cache, toolchain, options):
    config = json.loads(source.read_text())
    graph = json.loads(source.with_name("package_graph.json").read_text())
    if graph["roots"] != ["tarot_squared"]:
        return source

    hooks = {}
    for package in config["packages"]:
        uri = urlparse(package["rootUri"])
        root = (source.parent / unquote(uri.path)).resolve()
        if any((root / "hook" / name).is_file() for name in ("build.dart", "link.dart")):
            hooks[package["name"]] = root
        if package["name"] != "tarot_squared" and uri.scheme != "file":
            return source
    if set(hooks) != {"flutter_soloud", "objective_c"}:
        return source

    packages = {p["name"]: p for p in graph["packages"]}
    required = set()
    pending = list(hooks)
    while pending:
        name = pending.pop()
        if name not in required:
            required.add(name)
            pending.extend(packages[name]["dependencies"])
    if "tarot_squared" in required:
        return source
    graph["packages"] = [
        {"name": "tarot_squared", "version": "0.0.0", "dependencies": sorted(hooks)},
        *(packages[name] for name in sorted(required)),
    ]
    config["packages"] = [p for p in config["packages"] if p["name"] in required]
    files = {
        "package_config.json": json.dumps(config, sort_keys=True),
        "package_graph.json": json.dumps(graph, sort_keys=True),
        "pubspec.yaml": json.dumps({"hooks": options}, sort_keys=True),
    }
    key = hashlib.sha256(toolchain)
    for contents in files.values():
        key.update(contents.encode())
    for folder in (hooks["flutter_soloud"] / "src", *(p / "hook" for p in hooks.values())):
        for path in sorted(folder.rglob("*")):
            if path.is_file():
                key.update(os.fsencode(path.relative_to(folder.parent)))
                key.update(hashlib.sha256(path.read_bytes()).digest())

    destination = cache / key.hexdigest()
    if not destination.exists():
        cache.mkdir(mode=0o700, parents=True, exist_ok=True)
        with tempfile.TemporaryDirectory(dir=cache) as temp:
            staging = Path(temp) / "config"
            staging.mkdir()
            for name, contents in files.items():
                (staging / name).write_text(contents)
            try:
                staging.rename(destination)
            except OSError:
                if not destination.is_dir():
                    raise
    if not os.access(destination, os.W_OK):
        return source
    if any((destination / name).read_text() != text for name, text in files.items()):
        return source
    return destination / "package_config.json"


def main(source, options):
    cache = Path.home() / "Library/Caches/GameArtifacts/tarot-host"
    try:
        compiler = subprocess.check_output(["xcrun", "--sdk", "macosx", "clang", "--version"])
        sdk = subprocess.check_output(["xcrun", "--sdk", "macosx", "--show-sdk-build-version"])
        return host_config(source, cache, compiler + sdk, options)
    except (OSError, KeyError, ValueError, subprocess.CalledProcessError) as error:
        print(f"Using local Flutter hooks: {error}", file=sys.stderr)
        return source


if __name__ == "__main__":
    source = Path(sys.argv[1]).resolve()
    result = main(source, json.loads(sys.argv[2]))
    print(sys.argv[1] if result == source else result)
