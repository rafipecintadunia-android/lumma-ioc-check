import argparse
import json
import os
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import c2_ioc_check
import deobfuscate_check
import exfil_ioc_check
import extension_ioc_check
import header_ioc_check
import sysinfo_ioc_check
import threat_intel_check

IGNORED_DIRS = {"__pycache__", ".git"}


def is_excluded(path: Path, excludes: set[str]) -> bool:
    norm = path.as_posix().lstrip("./")
    if norm in excludes or str(path) in excludes:
        return True
    return any(part in IGNORED_DIRS for part in path.parts)


def collect_targets(target: Path, excludes: set[str]) -> list[Path]:
    if target.is_file():
        return [] if is_excluded(target, excludes) else [target]

    collected: list[Path] = []
    for root, dirs, files in os.walk(target):
        dirs[:] = [d for d in dirs if d not in IGNORED_DIRS]
        for name in files:
            fpath = Path(root) / name
            if not is_excluded(fpath, excludes):
                collected.append(fpath)
    return sorted(collected)


def scan_target(target: Path, excludes: set[str]) -> dict[str, dict]:
    findings: dict[str, dict] = {}

    for fpath in collect_targets(target, excludes):
        entry: dict[str, object] = {}

        ext_res = extension_ioc_check.scan_file(fpath)
        if ext_res:
            entry["extensions_and_artifacts"] = ext_res

        c2_res = c2_ioc_check.scan_file(fpath)
        if c2_res:
            entry["network_and_api"] = c2_res

        sysinfo_res = sysinfo_ioc_check.scan_file(fpath)
        if sysinfo_res:
            entry["system_info"] = sysinfo_res

        exfil_res = exfil_ioc_check.scan_file(fpath)
        if exfil_res:
            entry["collection_and_exfil"] = exfil_res

        header_res = header_ioc_check.scan_file(fpath)
        if header_res:
            entry["header_routines"] = header_res

        threat_res = threat_intel_check.scan_file(fpath)
        if threat_res:
            entry["threat_intel_context"] = threat_res

        if hasattr(deobfuscate_check, "scan_file"):
            deob_res = deobfuscate_check.scan_file(fpath)
            if deob_res:
                entry["deobfuscation"] = deob_res

        if entry:
            findings[str(fpath)] = entry

    return findings


def build_summary(findings: dict[str, dict]) -> dict[str, int]:
    counts: dict[str, int] = {}
    for file_findings in findings.values():
        for category in file_findings:
            counts[category] = counts.get(category, 0) + 1
    return counts


def main() -> None:
    parser = argparse.ArgumentParser(description="Unified read-only static IOC scanner.")
    parser.add_argument("target", help="File or directory to scan")
    parser.add_argument(
        "--exclude",
        nargs="*",
        default=[],
        help="File paths or relative names to skip (e.g. MAIN/ioc_scanner.py)",
    )
    parser.add_argument(
        "--exclude-self",
        action="store_true",
        help="Skip this scanner script file during directory scans",
    )
    parser.add_argument(
        "--summary",
        action="store_true",
        help="Include per-category file hit counts in output",
    )
    args = parser.parse_args()

    target = Path(args.target)
    excludes = {p.lstrip("./") for p in args.exclude}
    if args.exclude_self:
        excludes.add(Path(__file__).name)
        excludes.add(Path("MAIN") / Path(__file__).name)

    findings = scan_target(target, excludes)
    payload: dict[str, object] = {"target": str(target), "findings": findings}
    if args.summary:
        payload["summary"] = build_summary(findings)

    print(json.dumps(payload, indent=2))


if __name__ == "__main__":
    main()
