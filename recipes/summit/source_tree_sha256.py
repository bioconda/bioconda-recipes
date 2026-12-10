"""Tracked-source digest of an unpacked SUMMIT release tarball.

SUMMIT's CMakeLists.txt records, in a clean git checkout, a SHA-256 over every tracked path, mode, size and content
digest (`git ls-files --stage`). A GitHub release tarball holds exactly the tracked files (the repository has no
symlinks, submodules or export-ignore attributes), so the same digest follows from the unpacked files.

    python source_tree_sha256.py SOURCE_DIR             print the digest
    python source_tree_sha256.py SOURCE_DIR EXPECTED    exit with an error unless the digest equals EXPECTED
"""
import hashlib
import os
import stat
import sys

# Written by conda-build into the work directory next to the unpacked source.
CONDA_BUILD_FILES = {"build_env_setup.sh", "conda_build.sh", "metadata_conda_debug.yaml"}


def tree_sha256(root):
    if os.path.exists(os.path.join(root, ".git")):
        sys.exit(f"{root} is a git checkout; run this on the unpacked release tarball")
    entries = []
    for dirpath, _, filenames in os.walk(root):
        for name in filenames:
            path = os.path.join(dirpath, name)
            rel = os.path.relpath(path, root).replace(os.sep, "/")
            if rel in CONDA_BUILD_FILES:
                continue
            st = os.lstat(path)
            if not stat.S_ISREG(st.st_mode):
                sys.exit(f"{rel} is not a regular file")
            with open(path, "rb") as fh:
                data = fh.read()
            mode = "100755" if st.st_mode & stat.S_IXUSR else "100644"
            entries.append((rel.encode(), mode, data))
    entries.sort(key=lambda e: e[0])  # git's index order: bytewise by path
    manifest = [b"summit-tracked-source-tree-sha256-v1\n"]
    for rel, mode, data in entries:
        manifest.append(f"{mode}:{len(rel)}:".encode() + rel
                        + f":{len(data)}:{hashlib.sha256(data).hexdigest()}\n".encode())
    return hashlib.sha256(b"".join(manifest)).hexdigest(), len(entries)


if __name__ == "__main__":
    digest, n = tree_sha256(sys.argv[1])
    if len(sys.argv) > 2 and digest != sys.argv[2]:
        sys.exit(f"The source ({n} files) has tracked-source digest {digest}, but the recipe says {sys.argv[2]}. "
                 "Update commit and tree_sha256 in meta.yaml for this release.")
    print(digest)
