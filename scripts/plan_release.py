# /// script
# requires-python = ">=3.11"
# ///
"""Bepaal de volgende release en werk typst.toml en CHANGELOG.md bij.

De workflow Release roept dit script aan. Het maakt geen git-tag en geen
GitHub-release; dat doet de workflow, zodat een mislukte push geen tag achterlaat.

  python scripts/plan_release.py plan --github-output "$GITHUB_OUTPUT"
  python scripts/plan_release.py apply 0.4.1
  python scripts/plan_release.py notes 0.4.1 --out "$RUNNER_TEMP/notes.md"
"""

from __future__ import annotations

import argparse
import re
import subprocess
import sys
from pathlib import Path

VERSION_RE = re.compile(r'(?m)^(version *= *")(\d+\.\d+\.\d+)(")[ \t]*$')
UNRELEASED_RE = re.compile(r"^## Unreleased[ \t]*\n(.*?)(?=^## |\Z)", re.M | re.S)
SECTION_RE = re.compile(r"^## {version}[ \t]*\n(.*?)(?=^## |\Z)", re.M | re.S)


def read_version(text: str) -> str:
    match = VERSION_RE.search(text)
    if match is None:
        raise ValueError("typst.toml heeft geen regel version = \"x.y.z\"")
    return match.group(2)


def set_version(text: str, version: str) -> str:
    new, count = VERSION_RE.subn(rf"\g<1>{version}\3", text, count=1)
    if count != 1:
        raise ValueError("typst.toml heeft geen regel version = \"x.y.z\"")
    return new


def _newline(text: str) -> str:
    return "\r\n" if "\r\n" in text else "\n"


def _heading_exists(text: str, version: str) -> bool:
    return re.search(rf"(?m)^## {re.escape(version)}[ \t]*$", text) is not None


def move_unreleased(text: str, version: str) -> str:
    """Schuif de tekst onder ## Unreleased naar ## <version>.

    Bestaat die kop al, dan blijft de changelog zoals hij is. Lege Unreleased
    krijgt bij een nieuwe kop één regel, zodat de release een notitie heeft.
    """
    if _heading_exists(text, version):
        return text
    match = UNRELEASED_RE.search(text)
    if match is None:
        raise ValueError("CHANGELOG.md mist de kop ## Unreleased")
    body = match.group(1).strip()
    if not body:
        body = "- Release."
    newline = _newline(text)
    block = (
        f"## Unreleased{newline}{newline}"
        f"## {version}{newline}{newline}"
        f"{body}{newline}{newline}"
    )
    return text[: match.start()] + block + text[match.end() :]


def notes_for(text: str, version: str) -> str:
    pattern = SECTION_RE.pattern.format(version=re.escape(version))
    match = re.compile(pattern, re.M | re.S).search(text)
    if match is None:
        return f"Release v{version}\n"
    body = match.group(1).strip()
    return (body or f"Release v{version}") + "\n"


def git(root: Path, *args: str) -> subprocess.CompletedProcess[str]:
    return subprocess.run(
        ["git", *args],
        cwd=root,
        check=False,
        capture_output=True,
        text=True,
        encoding="utf-8",
    )


def _tag_commit(root: Path, tag: str) -> str | None:
    result = git(root, "rev-parse", "-q", "--verify", f"refs/tags/{tag}^{{commit}}")
    if result.returncode != 0:
        return None
    return result.stdout.strip()


def _version_at(root: Path, tag: str) -> str:
    result = git(root, "show", f"{tag}:typst.toml")
    if result.returncode != 0:
        raise RuntimeError(result.stderr.strip() or f"kan typst.toml niet lezen op {tag}")
    return read_version(result.stdout)


def plan(root: Path) -> dict[str, str]:
    version = read_version((root / "typst.toml").read_text(encoding="utf-8"))
    tag = f"v{version}"
    tagged = _tag_commit(root, tag)
    if tagged is None:
        return {
            "action": "publish",
            "version": version,
            "message": f"Tag {tag} ontbreekt; publiceer {version}.",
        }
    try:
        at_tag = _version_at(root, tag)
    except ValueError as exc:
        return {"action": "error", "version": version, "message": f"Tag {tag}: {exc}"}
    if at_tag != version:
        return {
            "action": "error",
            "version": version,
            "message": (
                f"Tag {tag} hoort niet bij versie {version}: op die tag staat {at_tag} "
                "in typst.toml. Een immutable release vergrendelt die tagnaam; "
                "verwijderen maakt de naam niet opnieuw bruikbaar. Verhoog version "
                "in typst.toml en publiceer die nieuwe versie."
            ),
        }
    head = git(root, "rev-parse", "HEAD")
    if head.returncode != 0:
        raise RuntimeError(head.stderr.strip() or "git rev-parse HEAD mislukt")
    if head.stdout.strip() == tagged:
        return {
            "action": "noop",
            "version": version,
            "message": f"{tag} wijst al naar deze commit.",
        }
    return {
        "action": "released",
        "version": version,
        "message": (
            f"{tag} is al gepubliceerd. Verhoog version in typst.toml voor een nieuwe release."
        ),
    }


def apply_version(root: Path, version: str) -> bool:
    if not re.fullmatch(r"\d+\.\d+\.\d+", version):
        raise ValueError(f"Ongeldige versie {version!r}")
    changed = False
    toml_path = root / "typst.toml"
    toml = toml_path.read_text(encoding="utf-8")
    new_toml = set_version(toml, version)
    if new_toml != toml:
        toml_path.write_text(new_toml, encoding="utf-8", newline="")
        changed = True
    changelog_path = root / "CHANGELOG.md"
    changelog = changelog_path.read_text(encoding="utf-8")
    new_changelog = move_unreleased(changelog, version)
    if new_changelog != changelog:
        changelog_path.write_text(new_changelog, encoding="utf-8", newline="")
        changed = True
    return changed


def write_github_output(path: Path, values: dict[str, str]) -> None:
    with path.open("a", encoding="utf-8", newline="\n") as handle:
        for key, value in values.items():
            if "\n" in value:
                handle.write(f"{key}<<EOF\n{value}\nEOF\n")
            else:
                handle.write(f"{key}={value}\n")


def main(argv: list[str]) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="cmd", required=True)

    plan_cmd = sub.add_parser("plan")
    plan_cmd.add_argument("--github-output")
    plan_cmd.add_argument("--root", type=Path, default=Path("."))

    apply_cmd = sub.add_parser("apply")
    apply_cmd.add_argument("version")
    apply_cmd.add_argument("--root", type=Path, default=Path("."))
    apply_cmd.add_argument("--github-output")

    notes_cmd = sub.add_parser("notes")
    notes_cmd.add_argument("version")
    notes_cmd.add_argument("--root", type=Path, default=Path("."))
    notes_cmd.add_argument("--out", type=Path, required=True)

    args = parser.parse_args(argv)
    root = args.root.resolve()

    if args.cmd == "plan":
        result = plan(root)
        print(result["message"])
        if args.github_output:
            write_github_output(
                Path(args.github_output),
                {
                    "action": result["action"],
                    "version": result["version"],
                    "message": result["message"],
                },
            )
        if result["action"] == "error":
            print(f"::error::{result['message']}")
            return 1
        return 0

    if args.cmd == "apply":
        changed = apply_version(root, args.version)
        print(f"changed={'true' if changed else 'false'}")
        if args.github_output:
            write_github_output(
                Path(args.github_output),
                {"changed": "true" if changed else "false"},
            )
        return 0

    notes = notes_for((root / "CHANGELOG.md").read_text(encoding="utf-8"), args.version)
    args.out.write_text(notes, encoding="utf-8", newline="\n")
    print(f"Notities geschreven naar {args.out}")
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main(sys.argv[1:]))
    except (ValueError, RuntimeError) as exc:
        print(f"::error::{exc}", file=sys.stderr)
        sys.exit(1)
