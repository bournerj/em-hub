#!/usr/bin/env python3
"""Fails if user-visible text isn't coming from a string catalog.

Two checks:

1. No raw text in UI code. Views, design-system components and the app target
   must not contain string literals as text (`Text("Hello")`, `Button("Save")`,
   `.navigationTitle("Home")`, `title: "..."`). Text comes from the typed key
   enums (TodayStrings, EngineeringStrings, ServiceStrings, SecurityStrings, DeliveryStrings, FinanceStrings, PeopleStrings, RisksStrings, GoalsStrings, ActionsStrings, NavigationStrings, DSStrings), which point into
   `Resources/Localizable.xcstrings`. Code after `#Preview` or
   `// MARK: - Previews` is skipped, because previews are developer-only.

2. The catalogs are healthy. Every key used in Swift exists in its module's
   catalog, no key is unused, every key has a translator comment, and every
   language has a translation for every key.

Run from anywhere: scripts/check_localisation.py
"""
import json
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent

# Code that must not contain raw text.
UI_DIRS = [
    "Modules/Sources/DesignSystem",
    "Modules/Sources/TodayUI",
    "Modules/Sources/EngineeringUI",
    "Modules/Sources/ServiceUI",
    "Modules/Sources/SecurityUI",
    "Modules/Sources/DeliveryUI",
    "Modules/Sources/FinanceUI",
    "Modules/Sources/PeopleUI",
    "Modules/Sources/RisksUI",
    "Modules/Sources/GoalsUI",
    "Modules/Sources/ActionsUI",
    "Modules/Sources/NavigationUI",
    "App/Sources",
]
# Modules that own a string catalog.
CATALOG_MODULES = ["DesignSystem", "TodayUI", "EngineeringUI", "ServiceUI", "SecurityUI", "DeliveryUI", "FinanceUI", "PeopleUI", "RisksUI", "GoalsUI", "ActionsUI", "NavigationUI"]
# Catalogs whose keys aren't used from Swift (the app's name, for Info.plist).
# They get every check except "used in code".
OTHER_CATALOGS = {"App (InfoPlist)": "App/Resources/InfoPlist.xcstrings"}

LITERAL = r'\(\s*"'
RAW_TEXT_RULES = [
    (r'\bText' + LITERAL, "use a key from the module's Strings enum"),
    (r'\bText\(\s*verbatim', "use a key from the module's Strings enum"),
    (r'\b(Button|Label|TextField|SecureField|Toggle|Section|Picker|Link|Menu|NavigationLink)' + LITERAL,
     "use a key from the module's Strings enum"),
    (r'\.(navigationTitle|accessibilityLabel|accessibilityHint|accessibilityValue|help|alert|confirmationDialog)' + LITERAL,
     "use a key from the module's Strings enum"),
    (r'\b(title|subtitle|message|placeholder|description|prompt):\s*"',
     "use a key from the module's Strings enum"),
    (r'\bDS[A-Za-z]+' + LITERAL, "pass a key from the module's Strings enum, not a literal"),
    (r'\bLocalizedStringResource' + LITERAL + r'[^"]*"[^"]*"\s*\)',
     "define keys in the module's Strings enum (with a bundle and a comment)"),
]
PREVIEW_START = re.compile(r'^\s*(#Preview|// MARK: - Previews)')
COMMENT_LINE = re.compile(r'^\s*//')

errors = []


def error(path, line, message):
    rel = path.relative_to(ROOT)
    errors.append(f"error: {rel}:{line}: {message}")


# ---- 1. raw text in UI code -------------------------------------------------
for ui_dir in UI_DIRS:
    for path in sorted((ROOT / ui_dir).rglob("*.swift")):
        # The Strings enums are where literals belong.
        if path.name.endswith("Strings.swift"):
            continue
        for number, line in enumerate(path.read_text().splitlines(), start=1):
            if PREVIEW_START.match(line):
                break
            if COMMENT_LINE.match(line):
                continue
            code = line.split("//")[0]
            for pattern, fix in RAW_TEXT_RULES:
                if re.search(pattern, code):
                    error(path, number, f"raw text in UI code; {fix}")
                    break

# ---- 2. catalogs ------------------------------------------------------------
all_languages = set()
catalogs = {}
catalog_paths = {m: ROOT / "Modules/Sources" / m / "Resources/Localizable.xcstrings" for m in CATALOG_MODULES}
catalog_paths.update({name: ROOT / path for name, path in OTHER_CATALOGS.items()})
for module, catalog_path in catalog_paths.items():
    if not catalog_path.exists():
        error(catalog_path, 1, "missing string catalog")
        continue
    try:
        catalog = json.loads(catalog_path.read_text())
    except json.JSONDecodeError as exc:
        error(catalog_path, exc.lineno, f"invalid JSON: {exc.msg}")
        continue
    catalogs[module] = (catalog_path, catalog)
    for key, entry in catalog.get("strings", {}).items():
        all_languages.update(entry.get("localizations", {}).keys())

for module, (catalog_path, catalog) in catalogs.items():
    keys_in_catalog = set(catalog.get("strings", {}).keys())

    if module in CATALOG_MODULES:
        keys_in_code = set()
        for path in (ROOT / "Modules/Sources" / module).rglob("*.swift"):
            text = path.read_text()
            keys_in_code.update(re.findall(r'LocalizedStringResource\(\s*"([^"]+)"', text))

        for key in sorted(keys_in_code - keys_in_catalog):
            error(catalog_path, 1, f'key "{key}" is used in code but missing from the catalog')
        for key in sorted(keys_in_catalog - keys_in_code):
            error(catalog_path, 1, f'key "{key}" is in the catalog but not used in code')

    source_language = catalog.get("sourceLanguage", "en")
    for key, entry in sorted(catalog.get("strings", {}).items()):
        if not entry.get("comment", "").strip():
            error(catalog_path, 1, f'key "{key}" has no comment for translators')
        localizations = entry.get("localizations", {})
        for language in sorted(all_languages | {source_language}):
            localization = localizations.get(language, {})
            # A plain string has one stringUnit; a plural one has a stringUnit
            # per plural category ("one", "other", ...), and needs "other".
            plural = localization.get("variations", {}).get("plural")
            if plural is not None:
                if "other" not in plural:
                    error(catalog_path, 1, f'key "{key}" ("{language}") has no "other" plural form')
                units = [(f'{language}, {form}', variant.get("stringUnit", {})) for form, variant in plural.items()]
            else:
                units = [(language, localization.get("stringUnit", {}))]
            for label, unit in units:
                if not unit.get("value", "").strip():
                    error(catalog_path, 1, f'key "{key}" has no "{label}" translation')
                elif unit.get("state") not in ("translated", None):
                    error(catalog_path, 1, f'key "{key}" ("{label}") is not marked translated')

if errors:
    print("\n".join(errors))
    sys.exit(1)
print("Localisation check passed.")
