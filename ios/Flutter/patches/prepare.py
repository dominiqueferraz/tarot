import errno
import hashlib
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile


def prepare(source, patch):
    cache = patch.parent.parent / "ephemeral" / "patched-plugins"
    digest = hashlib.sha256(patch.read_bytes()).hexdigest()[:16]
    target = cache / f"{patch.stem}-{digest}"
    if target.is_dir():
        return target

    cache.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=cache) as scratch:
        package = Path(scratch) / "package"
        shutil.copytree(source, package, ignore=shutil.ignore_patterns(".swiftpm", ".build"))
        subprocess.run(["patch", "-s", "-F", "0", "-p1", "-i", patch], cwd=package, stdout=sys.stderr, check=True)
        try:
            package.rename(target)
        except OSError as error:
            if error.errno not in (errno.EEXIST, errno.ENOTEMPTY) or not target.is_dir():
                raise
    return target


if __name__ == "__main__":
    print(prepare(*(Path(arg).resolve() for arg in sys.argv[1:])))
