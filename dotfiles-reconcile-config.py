#!/usr/bin/env python3
"""Interactively reconcile unsymlinked ~/.config entries into the dotfiles repo."""
import argparse
import os
import re
import stat
import sys
from pathlib import Path

SOURCE = Path("/home/gwagner/.config")
DEST = Path("/home/gwagner/code/github.com/gwagner/dotfiles/config")
MAX_FILE = 4 * 1024 * 1024
MAX_TOTAL = 64 * 1024 * 1024
MAX_ENTRIES = 10000

# Intentionally conservative: even empty/placeholder secret assignments are flagged.
RULES = [
    ("credential assignment", re.compile(
        r"""(?ix)(?<![\w-])(?:[\w-]*[-_])?(?:password|passwd|pwd|passphrase|"""
        r"""(?:api|access|secret|private|client|consumer|signing|encryption|ssh|auth)[-_ ]?key|"""
        r"""(?:access|refresh|auth|bearer|session|id|personal[-_ ]?access)[-_ ]?token|"""
        r"""(?:client|consumer)[-_ ]?secret|token|secret|authorization|credentials|cookie)"""
        r"""["']?\s*(?:=|:)\s*""")),
    ("credential in XML", re.compile(
        r"(?i)<\s*(?:password|passwd|passphrase|api[-_]?key|token|secret)\s*>")),
    ("credential argument", re.compile(
        r"(?i)(?:--password|--passwd|--passphrase|--api[-_]?key|--token)\s+\S")),
    ("private key", re.compile(r"-----BEGIN [A-Z0-9 ]*PRIVATE KEY-----")),
    ("credential-bearing URL", re.compile(r"\b[a-zA-Z][a-zA-Z0-9+.-]*://[^\s/:@]+:[^\s/@]+@")),
    ("bearer token", re.compile(r"(?i)\bbearer\s+[a-z0-9._~+/-]{12,}")),
    ("known token format", re.compile(
        r"\b(?:AKIA[A-Z0-9]{16}|ASIA[A-Z0-9]{16}|"
        r"gh[pousr]_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|"
        r"xox[baprs]-[A-Za-z0-9-]{10,}|sk-(?:proj-)?[A-Za-z0-9_-]{20,}|"
        r"ya29\.[A-Za-z0-9_-]{20,}|"
        r"eyJ[A-Za-z0-9_-]{8,}\.[A-Za-z0-9_-]{8,}\.[A-Za-z0-9_-]{8,})\b")),
]

SENSITIVE = re.compile(
    r"(?i)(?:^|[._-])(?:credentials?|passwords?|secrets?|tokens?|"
    r"keyrings?|cookies?|login[ _-]?data|id_rsa|id_ed25519|id_ecdsa|"
    r"auth|netrc|kubeconfig|htpasswd|shadow)(?:$|[._-])"
)
SENSITIVE_EXTENSIONS = {".pem", ".key", ".p12", ".pfx", ".jks", ".kdbx",
                        ".sqlite", ".sqlite3", ".db", ".db-wal", ".db-shm"}


def exists(path):
    """Also detect dangling symlinks."""
    return os.path.lexists(path)


def scan(root):
    """Return findings without printing the actual contents or secret values."""
    findings = []
    total = 0
    entries = 0
    pending = [root]
    while pending:
        path = pending.pop()
        entries += 1
        if entries > MAX_ENTRIES:
            findings.append((root, "too many entries; scan incomplete"))
            break
        try:
            info = path.lstat()
            if SENSITIVE.search(path.name) or path.name.startswith(".env") or (
                path.suffix.lower() in SENSITIVE_EXTENSIONS
            ) or path.name == ".git":
                findings.append((path, "sensitive filename or repository metadata"))
                continue
            if stat.S_ISLNK(info.st_mode):
                findings.append((path, "nested symlink; target not scanned"))
                continue
            if stat.S_ISDIR(info.st_mode):
                pending.extend(sorted(path.iterdir(), reverse=True))
                continue
            if not stat.S_ISREG(info.st_mode):
                findings.append((path, "special file; cannot safely scan"))
                continue
            if info.st_size > MAX_FILE or total + info.st_size > MAX_TOTAL:
                findings.append((path, "scan size limit exceeded"))
                continue

            # O_NOFOLLOW prevents accidentally reading a replaced symlink.
            flags = os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK
            fd = os.open(path, flags)
            with os.fdopen(fd, "rb") as handle:
                if not stat.S_ISREG(os.fstat(handle.fileno()).st_mode):
                    findings.append((path, "file type changed during scan"))
                    continue
                raw = handle.read(MAX_FILE + 1)
            total += len(raw)
            if len(raw) > MAX_FILE or total > MAX_TOTAL:
                findings.append((path, "scan size limit exceeded"))
                continue
            if b"\x00" in raw:
                findings.append((path, "binary data; cannot safely scan"))
                continue
            try:
                content = raw.decode("utf-8")
            except UnicodeDecodeError:
                findings.append((path, "not UTF-8 text; cannot safely scan"))
                continue
            if any(ord(c) < 32 and c not in "\t\r\n" for c in content):
                findings.append((path, "binary/control data; cannot safely scan"))
                continue
            for label, pattern in RULES:
                match = pattern.search(content)
                if match:
                    line = content.count("\n", 0, match.start()) + 1
                    findings.append((path, f"{label} (line {line})"))
        except OSError as exc:
            findings.append((path, f"unable to scan ({exc.strerror or type(exc).__name__})"))
    return findings


def show_findings(findings, source):
    for path, reason in findings[:25]:
        print(f"    {str(path.relative_to(source))!r}: {reason}")
    if len(findings) > 25:
        print(f"    ... {len(findings) - 25} additional findings")


def migrate(src, dst):
    # Rename instead of copy/delete; if filesystems differ, fail without moving.
    if exists(dst):
        raise FileExistsError(f"Destination already exists: {dst}")
    if src.is_symlink():
        raise RuntimeError("Source became a symlink")
    os.rename(src, dst)
    try:
        src.symlink_to(dst, target_is_directory=dst.is_dir())
    except OSError:
        # Never overwrite an entry recreated by a running application.
        if not exists(src):
            os.rename(dst, src)
        else:
            raise RuntimeError(f"Could not link; original item remains at {dst}")
        raise


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", type=Path, default=SOURCE)
    parser.add_argument("--dest", type=Path, default=DEST)
    parser.add_argument("--dry-run", action="store_true", help="Scan only; do not move anything")
    args = parser.parse_args()
    source, dest = args.source.expanduser().resolve(), args.dest.expanduser().resolve()
    if not source.is_dir() or not dest.is_dir():
        parser.error("Both source and destination directories must already exist")
    if source == dest or source in dest.parents or dest in source.parents:
        parser.error("Source and destination must be separate directories")
    if not args.dry_run and not sys.stdin.isatty():
        parser.error("Interactive terminal required (or use --dry-run)")

    candidates = [p for p in sorted(source.iterdir()) if not p.is_symlink()]
    print(f"Found {len(candidates)} unsymlinked entries in {source}")
    print(f"Destination: {dest}")
    counts = dict(moved=0, blocked=0, skipped=0, eligible=0)
    for src in candidates:
        dst = dest / src.name
        print(f"\n{src.name!r}")
        if exists(dst):
            print("  SKIP: destination already exists; nothing overwritten")
            counts["skipped"] += 1
            continue
        findings = scan(src)
        if findings:
            print("  BLOCKED: potential secrets or content that could not be scanned")
            show_findings(findings, source)
            counts["blocked"] += 1
            continue
        print("  No known secret indicators found (not a guarantee).")
        if args.dry_run:
            counts["eligible"] += 1
            continue
        try:
            answer = input("  Move into dotfiles and create symlink? [y/N/q] ").strip().lower()
        except EOFError:
            break
        if answer == "q":
            break
        if answer not in {"y", "yes"}:
            counts["skipped"] += 1
            continue
        # Recheck after the prompt in case an application updated its configuration.
        findings = scan(src)
        if findings:
            print("  BLOCKED: second scan found potential secrets or unscannable data")
            show_findings(findings, source)
            counts["blocked"] += 1
            continue
        try:
            migrate(src, dst)
            print(f"  MOVED: {src} -> {dst}")
            counts["moved"] += 1
        except (OSError, RuntimeError) as exc:
            print(f"  ERROR: {exc}")
            counts["blocked"] += 1
    print("\nSummary: " + ", ".join(f"{k}={v}" for k, v in counts.items()))
    print("Review git status and git diff --cached before committing or pushing.")


if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        print("\nStopped.")
        sys.exit(130)
