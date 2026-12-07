"""Exercise the docs validator with staged changes in disposable Git repositories."""

import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest


VALIDATOR = Path(__file__).resolve().with_name("check_docs_rules.py")


class DocsRulesTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix="gymsas-docs-hook-test-")
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.git("init", "--quiet")

    def git(self, *args):
        return subprocess.run(
            ["git", *args], cwd=self.root, check=True, capture_output=True,
        )

    def file(self, name, content):
        path = self.root / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(content, encoding="utf-8")
        return path

    def guard(self):
        return subprocess.run(
            [sys.executable, str(VALIDATOR)], cwd=self.root, capture_output=True, text=True,
        )

    def commit_fixture(self):
        self.git("add", ".")
        self.git("-c", "user.name=Docs Test", "-c", "user.email=docs@example.invalid",
                 "-c", "core.hooksPath=/dev/null", "commit", "--quiet", "-m", "fixture")

    def test_checks_staged_import_even_if_working_tree_is_fixed(self):
        feature = "lib/features/example/presentation/screen.dart"
        self.file(feature, "import 'package:firebase_auth/firebase_auth.dart';\n")
        self.git("add", feature)
        self.file(feature, "import 'package:flutter/material.dart';\n")
        result = self.guard()
        self.assertEqual(result.returncode, 1, result.stdout)
        self.assertIn(f"[ARQ-01] {feature}:1", result.stdout)

    def test_allows_provider_adapters_and_ignores_dart_comments(self):
        self.file("packages/gymsas_auth/lib/src/infrastructure/auth.dart",
                  "import 'package:flutter_secure_storage/flutter_secure_storage.dart';\n")
        self.file("lib/features/example/presentation/screen.dart",
                  "// import 'package:http/http.dart';\n/* Text('Comentario') */\nText('\u0024date · \u0024time');\n")
        self.git("add", ".")
        result = self.guard()
        self.assertEqual(result.returncode, 0, result.stdout)

    def test_checks_new_visible_literals_without_blocking_legacy_text(self):
        feature = "lib/features/example/presentation/screen.dart"
        self.file(feature, "Text('Texto heredado');\n")
        self.commit_fixture()
        self.file(feature, "Text('Texto heredado');\nText(\n  'Texto nuevo',\n);\n")
        self.git("add", feature)
        result = self.guard()
        self.assertEqual(result.returncode, 1, result.stdout)
        self.assertIn(f"[L10N-01] {feature}:3", result.stdout)
        self.assertNotIn("Texto heredado", result.stdout)
        self.assertNotIn("Texto nuevo", result.stdout)

    def test_documentation_links_must_resolve_in_the_index(self):
        self.file("docs/README.md", "[Detalle](rules/testing.md#pruebas)\n")
        self.file("docs/rules/testing.md", "# Pruebas\n")
        self.git("add", "docs/README.md")
        result = self.guard()
        self.assertEqual(result.returncode, 1, result.stdout)
        self.assertIn("[DOC-02]", result.stdout)
        self.git("add", "docs/rules/testing.md")
        self.assertEqual(self.guard().returncode, 0)
        self.commit_fixture()
        self.git("rm", "docs/rules/testing.md")
        self.assertIn("[DOC-02]", self.guard().stdout)

    def test_rejects_unsupported_doc_folder_and_missing_heading(self):
        self.file("docs/legacy/guide.md", "# Guía\n")
        self.file("docs/spec/access.md", "# Acceso\n")
        self.file("README.md", "[Acceso](docs/spec/access.md#encabezado-inexistente)\n")
        self.git("add", ".")
        result = self.guard()
        self.assertEqual(result.returncode, 1, result.stdout)
        self.assertIn("[DOC-01]", result.stdout)
        self.assertIn("[DOC-02]", result.stdout)

    def configure_localization(self, english, spanish):
        self.file("pubspec.yaml", "name: fixture\n")
        self.file("l10n.yaml", "arb-dir: lib/l10n\n")
        self.file("lib/l10n/app_es.arb", json.dumps(spanish))
        self.file("lib/l10n/app_en.arb", json.dumps(english))

    def test_detects_missing_keys_and_incompatible_placeholders(self):
        def labels(kind):
            return {"title": "OK", "count": "{value}", "@count": {"placeholders": {"value": {"type": kind}}}}

        self.configure_localization({**labels("String"), "count": "Missing value"},
                                    {**labels("int"), "extra": "Texto"})
        self.git("add", ".")
        result = self.guard()
        self.assertEqual(result.returncode, 1, result.stdout)
        self.assertIn("[L10N-02]", result.stdout)
        self.assertIn("extra", result.stdout)
        self.assertIn("placeholders de count", result.stdout)
        self.assertIn("count omite placeholders", result.stdout)

    def test_regenerates_from_the_index_and_compares_with_the_staged_output(self):
        self.configure_localization(
            {"label": "Staged {count}"},
            {"label": "Preparado {count}", "@label": {"placeholders": {"count": {"type": "int"}}}},
        )
        output = "lib/l10n/app_localizations.dart"
        self.file(output, "stale\n")
        self.git("add", ".")
        self.file("lib/l10n/app_en.arb", '{"label":"Unstaged"}')
        self.file(output, "generated\n")
        flutter = self.file(
            ".fvm/flutter_sdk/bin/flutter",
            "#!/bin/sh\nset -eu\ngrep -q Staged lib/l10n/app_en.arb\n"
            "printf 'generated\\n' > lib/l10n/app_localizations.dart\n",
        )
        flutter.chmod(0o755)
        result = self.guard()
        self.assertEqual(result.returncode, 1, result.stdout)
        self.assertIn(f"[L10N-03] {output}", result.stdout)
        self.git("add", output)
        result = self.guard()
        self.assertEqual(result.returncode, 0, result.stdout)


if __name__ == "__main__":
    unittest.main()
