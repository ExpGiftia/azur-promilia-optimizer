"""Check the four language tables and user guides without starting CrossOver."""
import json
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent
UI = ["Deploy.swift", "JPLaunch.swift", "JPProfile.swift", "ExternalFX.swift"]
GUIDES = ["使用说明.md", "README.zh-TW.md", "README.ja.md", "README.en.md"]
source = (ROOT / "Localization.swift").read_text(encoding="utf-8")
rows = re.findall(r"case \.(\w+):\s*return (\[[^\n]+\])", source)
catalog = {key: json.loads(values) for key, values in rows}


class Locales(unittest.TestCase):
    def test_catalog(self):
        self.assertEqual(len(catalog), len(rows))
        self.assertGreater(len(catalog), 170)
        self.assertTrue(all("M4" in s for s in catalog["hardware"]))
        code = "\n".join((ROOT / path).read_text(encoding="utf-8") for path in UI)
        self.assertEqual(set(re.findall(r"\bL\(\.(\w+)", code)), set(catalog))
        for key, values in catalog.items():
            with self.subTest(key=key):
                self.assertEqual(len(values), 4)
                self.assertTrue(all(v.strip() for v in values))
                symbols = {tuple(sorted(re.findall(r"\{\d+\}", v))) for v in values}
                self.assertEqual(len(symbols), 1)
                self.assertNotRegex(values[3], r"[一-鿿ぁ-ヿ]")
                self.assertNotRegex(values[2], r"请选择|待启动|启动器|请点击|教程|下さい|してくれ|しろ。|しなさい|するな。")
                self.assertNotIn("\ufffd", "".join(values))
        for line in code.splitlines():
            if '.tag("zh-' in line or '.tag("ja")' in line:
                continue
            self.assertNotRegex(line, r"[一-鿿ぁ-ヿ]")

    def test_guides(self):
        build = (ROOT / "build.sh").read_text(encoding="utf-8")
        for i, filename in enumerate(GUIDES):
            with self.subTest(guide=filename):
                text = (ROOT / filename).read_text(encoding="utf-8")
                self.assertIn(filename, build)
                resource = "README.zh-CN.md" if i == 0 else filename
                self.assertIn(resource, build)
                self.assertIn('return "' + resource[:-3] + '"', source)
                for term in ["M4", "ARM64", "DXMT", "MetalFX", "192 DPI", "DLSS 5", "Windows",
                             "Resources/Bin/XXMI Launcher.exe", "Yostar", "MSync"]:
                    self.assertIn(term, text, f"{filename}: {term}")
                self.assertLess(text.index("DXMT"), text.index("DLSS 5"))
                self.assertNotIn("bilibili.com", text)
                self.assertNotIn("\ufffd", text)
                if i == 2:
                    for label in ["setup", "backend", "scaling", "internalSR", "deploy",
                                  "pair", "paths", "showCopy", "legacy", "gpuTest", "results"]:
                        self.assertIn(catalog[label][i], text)
                    self.assertNotRegex(text, r"しろ。|してくれ|しなさい|するな。|下さい|请|启动|日服")


if __name__ == "__main__":
    unittest.main()
