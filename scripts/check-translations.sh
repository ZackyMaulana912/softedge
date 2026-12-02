#!/bin/bash
# Checks that every text the app shows has an Indonesian translation,
# and that Resources/Localizable.xcstrings holds no text the code no longer uses.
# Xcode collects the texts from the code itself, so a text added without a
# translation is caught here instead of showing up in English for Indonesian users.
set -euo pipefail
cd "$(dirname "$0")/.."

for tool in xcodegen xcodebuild python3; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        echo "Error: $tool tidak ditemukan." >&2
        exit 1
    fi
done

mkdir -p build
EXPORT="build/translations"
rm -rf "$EXPORT"

xcodegen generate --quiet
if ! xcodebuild -exportLocalizations -project RoundedCorners.xcodeproj \
    -scheme RoundedCorners -derivedDataPath build/translations.noindex \
    -localizationPath "$EXPORT" -exportLanguage id > build/translations.log 2>&1; then
    tail -20 build/translations.log >&2
    echo "Teks app gagal dikumpulkan. Log lengkap: build/translations.log" >&2
    exit 1
fi

python3 -I - "$EXPORT/id.xcloc" <<'EOF'
import json, re, sys
import xml.etree.ElementTree as ET

xcloc = sys.argv[1]
ns = {"x": "urn:oasis:names:tc:xliff:document:1.2"}
placeholder = re.compile(r"%(?:\d+\$)?(lld|ld|d|@|f)")

problems = []
root = ET.parse(f"{xcloc}/Localized Contents/id.xliff").getroot()
for file in root.findall("x:file", ns):
    if not file.get("original", "").endswith("Localizable.xcstrings"):
        continue
    for unit in file.iter(f"{{{ns['x']}}}trans-unit"):
        source = unit.find("x:source", ns).text or ""
        target = unit.find("x:target", ns)
        if target is None or not (target.text or "").strip():
            problems.append(f"belum diterjemahkan: {source!r}")
        elif sorted(placeholder.findall(source)) != sorted(placeholder.findall(target.text)):
            problems.append(f"isian %@ atau %lld tidak sama: {source!r} -> {target.text!r}")

catalog = json.load(open(f"{xcloc}/Source Contents/Resources/Localizable.xcstrings"))
for key, entry in catalog["strings"].items():
    if entry.get("extractionState") == "stale":
        problems.append(f"tidak dipakai lagi di kode: {key!r}")

for line in problems:
    print(line)
if problems:
    print(f"{len(problems)} masalah di terjemahan (Resources/Localizable.xcstrings).")
    sys.exit(1)
print("Semua teks sudah diterjemahkan.")
EOF
