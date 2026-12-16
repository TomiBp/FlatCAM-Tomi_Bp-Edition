# -*- coding: utf-8 -*-
"""Refresh the central build date without replacing other metadata or helpers."""
import re
from datetime import datetime
from pathlib import Path

from appCommon import build_info

ROOT = Path(__file__).resolve().parent
TARGET = ROOT / "appCommon" / "build_info.py"

BUILD_VERSION = build_info.BUILD_VERSION
BUILD_EDITION = build_info.BUILD_EDITION
GITHUB_URL = build_info.GITHUB_URL
BUILD_DATE = datetime.now().strftime("%Y.%m.%d")

content = TARGET.read_text(encoding="utf-8")
content, count = re.subn(
    r'(?m)^BUILD_DATE\s*=\s*["\'].*?["\']\s*$',
    'BUILD_DATE = "{}"'.format(BUILD_DATE),
    content
)
if count != 1:
    raise RuntimeError("A BUILD_DATE sort nem sikerult egyertelmuen frissiteni.")

TARGET.write_text(content, encoding="utf-8")
print("Build information updated:")
print("  Version : {}".format(BUILD_VERSION))
print("  Edition : {}".format(BUILD_EDITION))
print("  Date    : {}".format(BUILD_DATE))
print("  File    : {}".format(TARGET))
