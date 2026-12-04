import argparse
import json
import os
import re
from pathlib import Path

IGNORED_DIRS = {"__pycache__", ".git"}

NETWORK_PATTERNS = [
    (re.compile(r"\b195\.123\.226\.91\b"), "IP indicator (195.123.226.91)"),
    (re.compile(r"/c2sock\b"), "HTTP path indicator (/c2sock)"),
    (re.compile(r"\bwininet\.dll\b", re.IGNORECASE), "WinINet module reference"),
    (re.compile(r"multipart/form-data", re.IGNORECASE), "Multipart form header pattern"),
]

FUNCTION_PATTERNS = [
    (re.compile(r"\bPrcssingMultipartRequest\b"), "PrcssingMultipartRequest"),
    (re.compile(r"\bAddRequestParameter\b"), "AddRequestParameter"),
    (re.compile(r"\bProcessAndSendData\b"), "ProcessAndSendData"),
]

API_RESOLVER_PATTERNS = [
    (re.compile(r"\bResolveTheHash\b"), "ResolveTheHash"),
    (re.compile(r"\bInternetOpenA(?:_Func)?\b"), "InternetOpenA"),
    (re.compile(r"\bHttpOpenRequestA(?:_Func)?\b"), "HttpOpenRequestA"),
]

PARAM_RE = re.compile(r"""\b(?:hwid|pid|lid)\b""", re.IGNORECASE)


def scan_file(path: Path) -> dict | None:
    try:
        content = path.read_text(encoding="utf-8", errors="ignore")
    except OSError:
        return None

    network_hits = [label for pat, label in NETWORK_PATTERNS if pat.search(content)]
    function_hits = [label for pat, label in FUNCTION_PATTERNS if pat.search(content)]
    api_resolver_hits = [label for pat, label in API_RESOLVER_PATTERNS if pat.search(content)]
    param_hits = sorted(set(m.group(0).lower() for m in PARAM_RE.finditer(content)))

    if network_hits or function_hits or api_resolver_hits or param_hits:
        return {
            "network_indicators": network_hits,
            "function_indicators": function_hits,
            "api_resolver_indicators": api_resolver_hits,
            "parameter_indicators": param_hits,
        }
    return None


def main() -> None:
    parser = argparse.ArgumentParser(description="Defensive static check for network, function, API, and parameter IOCs.")
    parser.add_argument("target", help="File or directory to scan")
    args = parser.parse_args()

    target = Path(args.target)
    findings = {}

    if target.is_file():
        res = scan_file(target)
        if res:
            findings[str(target)] = res
    else:
        for root, dirs, files in os.walk(target):
            dirs[:] = [d for d in dirs if d not in IGNORED_DIRS]
            for name in files:
                fpath = Path(root) / name
                res = scan_file(fpath)
                if res:
                    findings[str(fpath)] = res

    print(json.dumps({"target": str(target), "findings": findings}, indent=2))


if __name__ == "__main__":
    main()
