# -*- coding: utf-8 -*-
"""Central build metadata for Tomi Bp Edition.

Automatically refreshed by update_build_info.py before creating a build.
"""

BUILD_VERSION = "8.994"
BUILD_DATE = "2026.12.27"
BUILD_EDITION = "Tomi Bp Edition"
GITHUB_URL = "https://github.com/TomiBp/FlatCAM-Tomi_Bp-Edition"


def build_identity_header(style='paren', comment_start='(', comment_stop=')'):
    """Build the common Tomi Bp Edition identity header for exported files."""
    identity = 'FlatCAM %s - %s - %s.' % (
        BUILD_VERSION, BUILD_EDITION, BUILD_DATE
    )
    github = 'GitHub: %s' % GITHUB_URL

    if style == 'semicolon':
        return ';%s\n;%s\n\n' % (identity, github)
    if style == 'hpgl':
        return 'CO "%s";\nCO "%s";\n' % (identity, github)
    if style == 'gerber':
        return 'G04 %s*\nG04 %s*\n' % (identity.rstrip('.'), github)
    return '%s%s%s\n%s%s%s\n\n' % (
        comment_start, identity, comment_stop,
        comment_start, github, comment_stop
    )
