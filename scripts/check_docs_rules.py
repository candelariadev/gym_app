#!/usr/bin/env python3
"""Validate the mechanical GymSAS documentation rules against the Git index."""

from collections import Counter
from functools import lru_cache
import json
import os
from pathlib import Path, PurePosixPath
import posixpath
import re
import shutil
import subprocess
import sys
import tempfile
from urllib.parse import unquote, urlsplit


DOC_GROUPS = {"domain", "rules", "skills", "spec"}
LAYER_NAMES = {"domain", "application", "presentation"}
PROVIDER_PACKAGES = {
    "dio", "flutter_secure_storage", "google_sign_in", "graphql", "graphql_flutter",
    "gymsas_firebase_auth", "gymsas_firebase_messaging", "http", "shared_preferences",
}
L10N_DIR = "lib/l10n/"
L10N_CONFIG = "l10n.yaml"
REVIEW_SPECS = {
    "docs/spec/access-and-plans.md": ("lib/features/auth/", "packages/gymsas_auth/"),
    "docs/spec/training-and-sync.md": (
        "lib/features/coach/", "lib/features/workout/", "packages/gymsas_offline/", "packages/gymsas_workouts/",
    ),
    "docs/spec/notifications-and-checkout.md": (
        "lib/features/notifications/", "lib/features/payments/",
        "packages/gymsas_notifications/", "packages/gymsas_payments/",
    ),
}
TOKENS = re.compile(
    r"(?P<comment>//[^\r\n]*|/\*[\s\S]*?\*/)"
    r"""|(?P<multiline>r?(?:'{3}[\s\S]*?'{3}|"{3}[\s\S]*?"{3}))"""
    r"""|r?(?P<quote>['"])(?P<value>(?:\\.|(?!(?P=quote))[^\r\n\\])*)(?P=quote)"""
)
DART_DIRECTIVE = re.compile(r"(?m)^[ \t]*(?:import|export)\s+[^;]+;")
UI_PREFIX = re.compile(r"\b(?:(?:Text|SelectableText)\s*\(|(?:tooltip|labelText|hintText|helperText)\s*:)\s*$")
INTERPOLATION = re.compile(r"\$\{[^{}]*\}|\$[A-Za-z_]\w*")
ARB_ARGUMENT = re.compile(r"\{\s*([A-Za-z_]\w*)\s*(?=[},])")
MARKDOWN_LINK = re.compile(r"""\]\(\s*(?:<([^>\n]+)>|([^\s)]+))(?:[ \t]+["'][^\n]*?["'])?\s*\)""")
MARKDOWN_FENCE = re.compile(r"^[ \t]*(\x60{3,}|~{3,})(.*)$")
MARKDOWN_HEADING = re.compile(r"^\s{0,3}#{1,6}\s+(.+?)\s*#*\s*$")


def git(root, *args):
    return subprocess.check_output(["git", "-C", root, *args], stderr=subprocess.DEVNULL)


class Index:
    def __init__(self, root):
        self.root = root
        self.blobs = {}
        for entry in git(root, "ls-files", "--stage", "-z").split(b"\0"):
            if not entry:
                continue
            metadata, name = entry.split(b"\t", 1)
            mode, oid, stage = metadata.decode().split()
            if stage != "0":
                raise ValueError("Resuelve los conflictos del índice antes de validar.")
            if mode in {"100644", "100755"}:
                self.blobs[os.fsdecode(name)] = oid

        self.changes = {}
        diff = git(root, "diff", "--cached", "--name-status", "--find-renames", "-z").split(b"\0")
        fields = iter(diff[:-1])
        for status in fields:
            previous = os.fsdecode(next(fields))
            if status.startswith((b"R", b"C")):
                name = os.fsdecode(next(fields))
                if status.startswith(b"R"):
                    self.changes[previous] = None
                    self.changes[name] = previous
                else:
                    self.changes[name] = None
            else:
                self.changes[previous] = None if status.startswith(b"A") else previous

    @lru_cache(maxsize=None)
    def read(self, name):
        return git(self.root, "cat-file", "blob", self.blobs[name])

    def text(self, name):
        return self.read(name).decode("utf-8")

    def previous_text(self, name):
        previous = self.changes[name]
        if previous is None:
            return ""
        try:
            return git(self.root, "cat-file", "blob", "HEAD:" + previous).decode("utf-8")
        except subprocess.CalledProcessError:
            return ""


def issue(rule, name, detail):
    return f"[{rule}] {name}: {detail}"


def mask_comments(code):
    return TOKENS.sub(
        lambda match: re.sub(r"[^\r\n]", " ", match[0]) if match["comment"] else match[0],
        code,
    )


def ui_literals(code):
    for token in TOKENS.finditer(code):
        prefix = code[max(0, token.start() - 120):token.start()]
        if not UI_PREFIX.search(prefix):
            continue
        value = token["value"]
        if value is None and token["multiline"]:
            value = token[0].removeprefix("r")[3:-3]
        if value and any(char.isalpha() for char in INTERPOLATION.sub("", value)):
            yield value, token.start()


def dart_issues(index, name):
    parts = PurePosixPath(name).parts
    production = name.startswith("lib/") or (name.startswith("packages/") and parts[2:3] == ("lib",))
    protected = set(parts[:-1]) & LAYER_NAMES or name.startswith("packages/gymsas_design_system/lib/")
    if not name.endswith(".dart") or not production or not protected:
        return
    code = mask_comments(index.text(name))
    for directive in DART_DIRECTIVE.finditer(code):
        for token in TOKENS.finditer(directive[0]):
            imported = token["value"] or ""
            package = imported.removeprefix("package:").split("/", 1)[0]
            if imported.startswith("package:") and (package.startswith("firebase_") or package in PROVIDER_PACKAGES):
                line = code.count("\n", 0, directive.start()) + 1
                yield issue("ARQ-01", f"{name}:{line}", "mueve el SDK, almacenamiento o transporte a un adaptador.")

    if "presentation" not in parts and not name.startswith("packages/gymsas_design_system/lib/"):
        return
    previous = Counter(value for value, _ in ui_literals(mask_comments(index.previous_text(name))))
    for value, offset in ui_literals(code):
        if previous[value]:
            previous[value] -= 1
        else:
            line = code.count("\n", 0, offset) + 1
            yield issue("L10N-01", f"{name}:{line}", "localiza el nuevo texto visible mediante ARB.")


def markdown_lines(text):
    fence = None
    for number, line in enumerate(text.splitlines(), 1):
        match = MARKDOWN_FENCE.match(line)
        if match:
            marker, tail = match.groups()
            if fence is None:
                fence = marker
            elif marker[0] == fence[0] and len(marker) >= len(fence) and not tail.strip():
                fence = None
        elif fence is None:
            yield number, line


def markdown_anchors(index, name):
    counts = Counter()
    for _, line in markdown_lines(index.text(name)):
        heading = MARKDOWN_HEADING.match(line)
        if heading:
            slug = re.sub(r"[^\w\s-]", "", heading[1].lower().strip()).replace(" ", "-")
            counts[slug] += 1
            yield slug if counts[slug] == 1 else f"{slug}-{counts[slug] - 1}"


def documentation_issues(index):
    docs_changed = any(name.startswith("docs/") for name in index.changes)
    targets_removed = bool(index.changes.keys() - index.blobs.keys())
    check_all = docs_changed or targets_removed
    if not check_all and "README.md" not in index.changes:
        return
    for name in sorted(index.changes.keys() & index.blobs.keys()):
        parts = PurePosixPath(name).parts
        if len(parts) >= 3 and parts[0] == "docs" and parts[1] not in DOC_GROUPS:
            yield issue("DOC-01", name, "usa una categoría principal: domain, rules, skills o spec.")

    directories = {str(parent) for name in index.blobs for parent in PurePosixPath(name).parents}
    for name in sorted(index.blobs):
        if name != "README.md" and not (check_all and name.startswith("docs/") and name.endswith(".md")):
            continue
        for number, line in markdown_lines(index.text(name)):
            for match in MARKDOWN_LINK.finditer(line):
                target = urlsplit(match[1] or match[2])
                if target.scheme or target.netloc:
                    continue
                path = unquote(target.path)
                destination = posixpath.normpath(posixpath.join(posixpath.dirname(name), path)) if path else name
                if path.startswith("/"):
                    destination = posixpath.normpath(path.lstrip("/"))
                if destination == ".." or destination.startswith("../"):
                    continue
                ref = f"{name}:{number}"
                if destination not in index.blobs and destination not in directories:
                    yield issue("DOC-02", ref, f"destino ausente del índice: {destination}")
                elif target.fragment and destination.endswith(".md"):
                    if unquote(target.fragment) not in markdown_anchors(index, destination):
                        yield issue("DOC-02", ref, f"el encabezado enlazado no existe en {destination}.")


def arb_signatures(data):
    return {
        key: {name: details.get("type") for name, details in
              data.get("@" + key, {}).get("placeholders", {}).items()}
        for key in data if not key.startswith("@")
    }


def localization_issues(index):
    if not any(name == L10N_CONFIG or name.startswith(L10N_DIR) for name in index.changes):
        return
    arb_files = sorted(name for name in index.blobs if name.startswith(L10N_DIR) and name.endswith(".arb"))
    required = {L10N_CONFIG, "pubspec.yaml", L10N_DIR + "app_es.arb", L10N_DIR + "app_en.arb"}
    for name in sorted(required - index.blobs.keys()):
        yield issue("L10N-02", name, "falta en el índice.")
    if not required <= index.blobs.keys():
        return

    invalid = False
    try:
        spanish = arb_signatures(json.loads(index.text(L10N_DIR + "app_es.arb")))
        for name in arb_files:
            catalog = json.loads(index.text(name))
            translated = arb_signatures(catalog)
            for key in sorted(spanish.keys() ^ translated.keys()):
                invalid = True
                yield issue("L10N-02", name, f"la clave {key} no coincide con el catálogo en español.")
            for key in sorted(spanish.keys() & translated.keys()):
                declared = catalog.get("@" + key, {}).get("placeholders")
                if declared is not None and spanish[key] != translated[key]:
                    invalid = True
                    yield issue("L10N-02", name, f"revisa los nombres y tipos de placeholders de {key}.")
                if spanish[key].keys() - set(ARB_ARGUMENT.findall(catalog[key])):
                    invalid = True
                    yield issue("L10N-02", name, f"la traducción de {key} omite placeholders de la plantilla.")
    except (ValueError, TypeError, AttributeError):
        yield issue("L10N-02", L10N_DIR, "corrige el JSON o los metadatos de los ARB preparados.")
        return
    if invalid:
        return

    sdk = Path(index.root) / ".fvm" / "flutter_sdk" / "bin" / "flutter"
    flutter = str(sdk) if sdk.is_file() else shutil.which("flutter")
    if flutter is None:
        yield issue("L10N-02", L10N_DIR, "configura Flutter con FVM para validar las traducciones del índice.")
        return

    with tempfile.TemporaryDirectory(prefix="gymsas-l10n-index-") as temporary:
        root = Path(temporary)
        for name in sorted(required | set(arb_files)):
            path = root / name
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(index.read(name))

        git_variables = set(git(index.root, "rev-parse", "--local-env-vars").decode().splitlines())
        env = {key: value for key, value in os.environ.items() if key not in git_variables}
        env.update(CI="true", FLUTTER_SUPPRESS_ANALYTICS="true")
        result = subprocess.run(
            [flutter, "--no-version-check", "gen-l10n"], cwd=root,
            env=env,
            capture_output=True, timeout=60,
        )
        if result.returncode:
            yield issue("L10N-03", L10N_DIR, "falló la regeneración aislada; revisa con fvm flutter gen-l10n.")
            return
        generated = {file.relative_to(root).as_posix(): file for file in root.glob(L10N_DIR + "app_localizations*.dart")}
        staged = {name for name in index.blobs if name.startswith(L10N_DIR + "app_localizations") and name.endswith(".dart")}
        if not generated:
            yield issue("L10N-03", L10N_CONFIG, "se esperaban clases generadas en lib/l10n; revisa la configuración.")
        for name in sorted(staged | generated.keys()):
            if name not in generated or name not in staged or generated[name].read_bytes() != index.read(name):
                yield issue("L10N-03", name, "regenera con fvm flutter gen-l10n e incluye la salida en el índice.")


def main():
    root = os.fsdecode(git(os.getcwd(), "rev-parse", "--show-toplevel")).strip()
    index = Index(root)
    findings = list(documentation_issues(index))
    findings.extend(localization_issues(index))
    for name in sorted(index.changes.keys() & index.blobs.keys()):
        findings.extend(dart_issues(index, name))
    for finding in findings:
        print(f"ERROR {finding}")
    for spec, prefixes in REVIEW_SPECS.items():
        if spec in index.blobs and spec not in index.changes and any(name.startswith(prefixes) for name in index.changes):
            print(f"REVISIÓN: contrasta estos cambios con {spec} si modifican el comportamiento.")
    if findings:
        print("Commit bloqueado por reglas de gym_app/docs.")
        return 1
    print("OK: reglas automatizadas de gym_app/docs verificadas en el índice.")
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (OSError, ValueError, subprocess.SubprocessError):
        print("ERROR: no se pudo verificar el índice o ejecutar Flutter. Revisa Git y el SDK local.")
        sys.exit(2)
