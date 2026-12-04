import argparse
import json
import os
import re
from pathlib import Path

IGNORED_DIRS = {"__pycache__", ".git"}

EXTENSION_IOCS = {
    "nkbihfbeogaeaoehlefnkodbefgpgknn": "MetaMask (Chrome)",
    "ejbalbakoplchlghecdalmeeeajnimhm": "MetaMask (Edge)",
    "ibnejdfjmmkpcnlpebklmnkoeoihofec": "TronLink",
    "fnjhmkhhmkbjkkabndcnnogagogbneec": "Ronin Wallet",
    "fhbohimaelbohpjbbldcngcnapndodjp": "Binance Chain Wallet",
    "hnfanknocfeofbddgcijnmhnfnkdnaad": "Coinbase Wallet",
    "bhghoamapcdpbohphigoooaddinpkbai": "Authenticator",
    "gaedmjdfmmahhbjefcbgaolhhanlaolb": "Authy",
}

BROWSER_ARTIFACTS = re.compile(
    r"(Local Extension Settings|Login Data|Web Data|Network\\Cookies|edx765)",
    re.IGNORECASE,
)


def scan_file(path: Path) -> dict | None:
    try:
        content = path.read_text(encoding="utf-8", errors="ignore")
    except OSError:
        return None

    matched_exts = {
        ext_id: label
        for ext_id, label in EXTENSION_IOCS.items()
        if ext_id in content
    }
    artifact_hits = sorted(set(m.group(0) for m in BROWSER_ARTIFACTS.finditer(content)))

    if matched_exts or artifact_hits:
        return {
            "extension_iocs": matched_exts,
            "artifact_indicators": artifact_hits,
        }
    return None


def main() -> None:
    parser = argparse.ArgumentParser(description="Defensive static check for browser/wallet IOCs.")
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
