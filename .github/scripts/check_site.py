#!/usr/bin/env python3
"""Checks for the static site under site/.

1. Internal links: every relative or root-absolute href/src points to an
   existing file, and every #fragment exists in the target page. Links to
   this repository on GitHub (blob/main/..., tree/main/...) point to an
   existing file or directory with the matching route.
2. Language parity: Japanese pages live at the root and English pages under
   en/, with the same structure.
3. v1 vocabulary: v1 decision words are used only in the archive (v1/), the
   v2 migration page, and the related-project pages kept with a v1 notice.
4. No redirect pages, and every page is reachable by following links from
   the top pages (site/index.html, site/en/index.html).
5. Search and sharing metadata: every page listed in sitemap.xml has a
   description, a canonical URL equal to its own URL, hreflang ja/en/x-default,
   Open Graph tags and a favicon; every page with a canonical URL is listed in
   sitemap.xml; the 404 pages are noindex.

Standard library only. Run from the repository root:
    python3 .github/scripts/check_site.py
"""

import re
import sys
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import unquote, urlsplit

SITE = Path("site")

# Pages allowed to use v1 vocabulary (paths relative to site/, both languages).
V1_ALLOWED = ("v1/", "v2/migration/", "value-review/", "vms/")
V1_TERMS = [
    r"DeferToPool",
    r"small_go",
    r"scale_go",
    r"decision_size",
    r"tail_signals?",
    r"scale_gate",
    r"Judgment Closure",
    r"[Dd]ecision [Pp]osture",
    r"Decision Closure",
    r"Resolution Handshake",
    r"action:\s*fix",
    r"\bRCL\b",
    r"PDΔA",
]


class Collector(HTMLParser):
    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.links = []
        self.ids = set()
        self.refresh = None
        self.text = []
        self._skip = 0

    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if "id" in a:
            self.ids.add(a["id"])
        if tag == "a" and "name" in a:
            self.ids.add(a["name"])
        for key in ("href", "src"):
            if a.get(key):
                self.links.append(a[key])
        if tag == "meta" and (a.get("http-equiv") or "").lower() == "refresh":
            self.refresh = a.get("content", "")
        if tag in ("script", "style"):
            self._skip += 1

    def handle_endtag(self, tag):
        if tag in ("script", "style") and self._skip:
            self._skip -= 1

    def handle_data(self, data):
        if not self._skip:
            self.text.append(data)


def parse(path):
    c = Collector()
    c.feed(path.read_text(encoding="utf-8"))
    return c


REPO_URL = re.compile(r"^https://github\.com/VCDesign-org/vcdesign/(blob|tree)/main/([^#?]*)")


def check_repo_link(url):
    """Links into this repository must use blob/ for files and tree/ for
    directories, and the path must exist in this checkout."""
    m = REPO_URL.match(url)
    if not m:
        return None
    kind, path = m.group(1), unquote(m.group(2)).rstrip("/")
    target = Path(path)
    if not target.exists():
        return f"repository path does not exist: {path}"
    if kind == "blob" and target.is_dir():
        return f"directory linked with blob/ (use tree/): {path}"
    if kind == "tree" and target.is_file():
        return f"file linked with tree/ (use blob/): {path}"
    return None


def resolve(page, url):
    parts = urlsplit(url)
    if parts.scheme or parts.netloc or url.startswith(("mailto:", "tel:", "javascript:")):
        return None, None
    target = unquote(parts.path)
    if not target:
        return page, parts.fragment
    if target.startswith("/"):
        path = SITE / target.lstrip("/")
    else:
        path = (page.parent / target)
    if target.endswith("/") or path.is_dir():
        path = path / "index.html"
    return Path(*[p for p in path.parts]), parts.fragment


def norm(p):
    return Path(str(p.resolve()).replace(str(Path.cwd().resolve()) + "/", ""))


def main():
    errors = []
    pages = sorted(SITE.rglob("*.html"))
    parsed = {norm(p): parse(p) for p in pages}

    # 1. links and fragments
    for page, c in parsed.items():
        for url in c.links:
            problem = check_repo_link(url)
            if problem:
                errors.append(f"{page}: {problem} ({url})")
                continue
            target, frag = resolve(page, url)
            if target is None:
                continue
            t = norm(target)
            if not t.exists():
                errors.append(f"{page}: broken link {url}")
                continue
            if frag and t.suffix == ".html" and t in parsed and frag not in parsed[t].ids:
                errors.append(f"{page}: missing anchor #{frag} in {url}")
        if c.refresh is not None:
            m = re.search(r"url=(.+)$", c.refresh, re.I)
            if m:
                target, _ = resolve(page, m.group(1).strip())
                if target is not None and not norm(target).exists():
                    errors.append(f"{page}: redirect target missing {m.group(1)}")

    # 2. language parity (ja at root, en under en/)
    ja = {p.relative_to(SITE) for p in parsed if p.parts[1] != "en"}
    en = {p.relative_to(SITE / "en") for p in parsed if p.parts[1] == "en"}
    for rel in sorted(ja - en):
        errors.append(f"site/{rel}: no English counterpart at site/en/{rel}")
    for rel in sorted(en - ja):
        errors.append(f"site/en/{rel}: no Japanese counterpart at site/{rel}")
    for p, c in parsed.items():
        if c.refresh is not None:
            errors.append(f"{p}: redirect pages are not used; link to the page from the site instead")

    # 3. v1 vocabulary
    pattern = re.compile("|".join(V1_TERMS))
    for p, c in parsed.items():
        rel = str(p.relative_to(SITE))
        if rel.startswith("en/"):
            rel = rel[3:]
        if rel.startswith(V1_ALLOWED):
            continue
        text = " ".join(c.text)
        for m in pattern.finditer(text):
            errors.append(f"{p}: v1 vocabulary '{m.group(0)}' outside v1/ and v2/migration/")

    # 4. reachability from the top pages
    seen = set()
    # The 404 pages are entry points too: nginx serves them for unknown URLs.
    stack = [Path("site/index.html"), Path("site/en/index.html"),
             Path("site/404.html"), Path("site/en/404.html")]
    while stack:
        page = stack.pop()
        if page in seen or page not in parsed:
            continue
        seen.add(page)
        for url in parsed[page].links:
            target, _ = resolve(page, url)
            if target is not None:
                stack.append(norm(target))
    for p in sorted(set(parsed) - seen):
        errors.append(f"{p}: not reachable from the top pages")

    # 5. search and sharing metadata
    sitemap = (SITE / "sitemap.xml").read_text(encoding="utf-8")
    listed = set(re.findall(r"<loc>https://vcdesign\.org/([^<]*)</loc>", sitemap))
    required = {
        "description": r'<meta name="description" content="[^"]+">',
        "og:title": r'<meta property="og:title" content="[^"]+">',
        "og:description": r'<meta property="og:description" content="[^"]+">',
        "og:image": r'<meta property="og:image" content="https://vcdesign\.org/assets/[^"]+">',
        "twitter:card": r'<meta name="twitter:card" content="[^"]+">',
        "hreflang ja": r'<link rel="alternate" hreflang="ja" href="[^"]+">',
        "hreflang en": r'<link rel="alternate" hreflang="en" href="[^"]+">',
        "hreflang x-default": r'<link rel="alternate" hreflang="x-default" href="[^"]+">',
        "favicon": r'<link rel="icon" href="[^"]+"',
    }
    for loc in sorted(listed):
        page = SITE / loc / "index.html"
        if not page.exists():
            errors.append(f"site/sitemap.xml: {loc or '/'} has no page")
            continue
        head = page.read_text(encoding="utf-8").split("</head>")[0]
        for name, pat in required.items():
            if not re.search(pat, head):
                errors.append(f"{page}: missing {name}")
        m = re.search(r'<link rel="canonical" href="([^"]+)">', head)
        want = f"https://vcdesign.org/{loc}"
        if not m or m.group(1) != want:
            errors.append(f"{page}: canonical should be {want}")
        og = re.search(r'<meta property="og:url" content="([^"]+)">', head)
        if not og or og.group(1) != want:
            errors.append(f"{page}: og:url should be {want}")
    for p in parsed:
        head = p.read_text(encoding="utf-8").split("</head>")[0]
        m = re.search(r'<link rel="canonical" href="https://vcdesign\.org/([^"]*)">', head)
        if m and m.group(1) not in listed:
            errors.append(f"{p}: has a canonical URL but is not in site/sitemap.xml")
    for p in (SITE / "404.html", SITE / "en" / "404.html"):
        if 'name="robots" content="noindex"' not in p.read_text(encoding="utf-8"):
            errors.append(f"{p}: should be noindex")

    if errors:
        print("Site check failed:")
        for e in errors:
            print("  " + e)
        return 1
    print(f"Site check passed ({len(parsed)} pages).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
