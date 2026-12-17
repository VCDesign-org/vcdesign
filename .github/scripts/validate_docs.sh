#!/usr/bin/env bash

set -euo pipefail

check_contains() {
  local file="$1"
  local pattern="$2"
  local message="$3"

  if ! grep -Eq "$pattern" "$file"; then
    echo "$message"
    exit 1
  fi
}

check_legacy_notice() {
  local root="$1"
  local pattern="$2"
  local label="$3"
  shift 3

  local missing=()
  local file
  while IFS= read -r file; do
    local skip=false
    local excluded
    for excluded in "$@"; do
      if [[ "$file" == "$excluded" ]]; then
        skip=true
        break
      fi
    done
    if [[ "$skip" == true ]]; then
      continue
    fi
    if ! grep -Eq "$pattern" "$file"; then
      missing+=("$file")
    fi
  done < <(find "$root" -name "index.html" | sort)

  if ((${#missing[@]} > 0)); then
    printf 'Missing legacy warning in %s pages:\n' "$label"
    printf '  %s\n' "${missing[@]}"
    exit 1
  fi
}

check_legacy_structure() {
  local root="$1"
  local notice_pattern="$2"
  local superseded_pattern="$3"
  local lineage_pattern="$4"
  shift 4

  local invalid=()
  local file
  while IFS= read -r file; do
    local skip=false
    local excluded
    for excluded in "$@"; do
      if [[ "$file" == "$excluded" ]]; then
        skip=true
        break
      fi
    done
    if [[ "$skip" == true ]]; then
      continue
    fi

    if ! python3 - "$file" "$notice_pattern" "$superseded_pattern" "$lineage_pattern" <<'PY'
import re
import sys
from pathlib import Path

path = Path(sys.argv[1])
notice_pattern = sys.argv[2]
superseded_pattern = sys.argv[3]
lineage_pattern = sys.argv[4]
text = path.read_text()

m = re.search(r'<div class="warning-box">(.*?)</div>\s*(<p><em>.*?</em></p>)\s*(<p><em>.*?</em></p>)', text, re.S)
if not m:
    raise SystemExit(1)

warning_inner = m.group(1)
if "<p><em>" in warning_inner:
    raise SystemExit(1)

if not re.search(notice_pattern, warning_inner, re.S):
    raise SystemExit(1)
if not re.search(superseded_pattern, m.group(2), re.S):
    raise SystemExit(1)
if not re.search(lineage_pattern, m.group(3), re.S):
    raise SystemExit(1)
PY
    then
      invalid+=("$file")
    fi
  done < <(find "$root" -name "index.html" | sort)

  if ((${#invalid[@]} > 0)); then
    printf 'Invalid legacy intro structure in pages:\n'
    printf '  %s\n' "${invalid[@]}"
    exit 1
  fi
}

# README leads with the five design principles; the v2 specification is
# described under a reference section.
check_contains README.md "Five design principles" \
  "Five design principles not found in README.md"
check_contains README.ja.md "5つの設計原則" \
  "5つの設計原則 not found in README.ja.md"
check_contains README.md "Reference: the specification \\(v2\\)" \
  "Reference section not found in README.md"
check_contains README.md "core/core.yaml" \
  "core/core.yaml not referenced in README.md"
check_contains README.md "core/policies.yaml" \
  "core/policies.yaml not referenced in README.md"
check_contains README.md "core/metrics.yaml" \
  "core/metrics.yaml not referenced in README.md"

check_contains specs/map.md "Authority Declaration" \
  "Authority Declaration not found in specs/map.md"
check_contains specs/map.md "core/core.yaml" \
  "core/core.yaml not referenced in specs/map.md"
check_contains specs/map.md "core/policies.yaml" \
  "core/policies.yaml not referenced in specs/map.md"
check_contains specs/map.md "core/metrics.yaml" \
  "core/metrics.yaml not referenced in specs/map.md"

# Site layout: Japanese at the root (site/index.html), English under site/en/.
# site/ja/ holds redirect pages for the previous layout only.
# The top pages carry the text (the five principles) and a reference section
# that points to the v2 specification and the canonical repository.
check_contains site/index.html 'id="principles"' \
  "Five principles section not found in site/index.html"
check_contains site/en/index.html 'id="principles"' \
  "Five principles section not found in site/en/index.html"
for top in site/index.html site/en/index.html; do
  check_contains "$top" 'id="reference"' \
    "Reference section not found in $top"
  check_contains "$top" "github.com/VCDesign-org/vcdesign" \
    "Canonical spec repository not referenced in $top"
done

# The Value Continuity page introduces the living philosophy (not v2), and
# carries the canonical repository's current license.
check_contains site/value-continuity/index.html "このページは、VCDesignのもとになる思想、Value Continuityの紹介です。" \
  "Philosophy notice not found in site/value-continuity/index.html"
check_contains site/en/value-continuity/index.html "This page introduces Value Continuity, the thinking behind VCDesign\\." \
  "Philosophy notice not found in site/en/value-continuity/index.html"
for vc in site/value-continuity/index.html site/en/value-continuity/index.html; do
  check_contains "$vc" "CC BY 4\\.0" "CC BY 4.0 not found in $vc"
  if grep -Eq "MIT License|仕様（v2）の解説|explains specification v2" "$vc"; then
    echo "Outdated license or v2 notice in $vc"
    exit 1
  fi
done

# v2 explanation pages are kept as reference and say so at the top.
for page in core decision examples ai migration; do
  check_contains "site/$page/index.html" "このページは仕様（v2）の解説です。現在のVCDesignは、" \
    "Reference notice not found in site/$page/index.html"
  check_contains "site/en/$page/index.html" "This page explains specification v2\\. VCDesign today is " \
    "Reference notice not found in site/en/$page/index.html"
done

# Archive pages: every index.html under legacy/ (except the hub, the YAML index
# and the validation report page) carries the historical notice.
check_legacy_notice site/legacy "歴史的ドキュメントのお知らせ" "ja" \
  "site/legacy/index.html" \
  "site/legacy/yaml/index.html" \
  "site/legacy/validation/index.html"

check_legacy_structure \
  site/legacy \
  "歴史的ドキュメントのお知らせ.*このページは過去の資料です。現在のVCDesignは、.*トップページの5つの原則" \
  "(本概念は、のちに仕様 v2（Core \\+ Policies \\+ Metrics）に統合されました|本ページの内容は VCDesign v2)" \
  "このドキュメントは現在のモデルに至る概念的系譜を表しています" \
  "site/legacy/index.html" \
  "site/legacy/yaml/index.html" \
  "site/legacy/validation/index.html"

check_legacy_notice site/en/legacy "Historical Document Notice" "en" \
  "site/en/legacy/index.html" \
  "site/en/legacy/yaml/index.html" \
  "site/en/legacy/validation/index.html"

check_legacy_structure \
  site/en/legacy \
  "Historical Document Notice.*This page is archival material\\. VCDesign today is .*the five principles on the home page" \
  "(This concept was later folded into specification v2 \\(Core \\+ Policies \\+ Metrics\\)|This page has been superseded by VCDesign v2)" \
  "This document represents the conceptual lineage that led to the current model" \
  "site/en/legacy/index.html" \
  "site/en/legacy/yaml/index.html" \
  "site/en/legacy/validation/index.html"

# Internal links, ja/en parity, and v1 vocabulary outside the archive.
python3 .github/scripts/check_site.py
