import argparse
import json
import os
import re
from pathlib import Path

PATTERNS = {
    "os_crypt_encrypted_key": re.compile(r"os_crypt\.encrypted_key", re.IGNORECASE),
    "ntdll_file_apis": re.compile(r"\b(NtQueryInformationFile|NtReadFile|NtClose)\b"),
    "djb2_seed_5381": re.compile(r"\b5381\b.*\b33\b|\b33\b.*\b5381\b", re.DOTALL),
}


def scan_file(file_path: Path) -> list[dict]:
    findings = []
    try:
        content = file_path.read_text(encoding="utf-8", errors="ignore")
    except OSError:
        return findings

    for name, regex in PATTERNS.items():
        matches = list(regex.finditer(content))
        if matches:
            findings.append({
                "indicator": name,
                "count": len(matches),
            })
    return findings


def scan_directory(target: Path) -> dict:
    report = {"target": str(target), "matches": {}}
    if target.is_file():
        res = scan_file(target)
        if res:
            report["matches"][str(target)] = res
        return report

    for root, _, files in os.walk(target):
        for fname in files:
            fpath = Path(root) / fname
            res = scan_file(fpath)
            if res:
                report["matches"][str(fpath)] = res
    return report


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Defensive static IOC/pattern scanner for analysis artifacts."
    )
    parser.add_argument("path", help="File or directory to scan")
    parser.add_argument("-o", "--output", help="Optional JSON report output path")
    args = parser.parse_args()

    report = scan_directory(Path(args.path))
    formatted = json.dumps(report, indent=2)
    print(formatted)

    if args.output:
        Path(args.output).write_text(formatted, encoding="utf-8")


if __name__ == "__main__":
    main()
