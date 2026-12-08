#!/bin/bash
# SPDX-License-Identifier: Apache-2.0
#
# check-docs.sh — documentation consistency checks for project docs.
# Scans only project documentation (*.md outside upstream Documentation/
# trees). Exit status 0 means all checks passed.

set -u
cd "$(dirname "$0")/.."
ROOT=$(pwd)
ALLOW="$ROOT/scripts/check-docs.allow"
FAIL=0

fail() { echo "FAIL: $*"; FAIL=1; }

mapfile -t DOCS < <(find . -path ./.git -prune -o -path ./agent-docs -prune -o -name '*.md' -print \
    | grep -v '^\./Documentation/' | sort)

if [ "${#DOCS[@]}" -eq 0 ]; then
    echo "No documentation files found."
    exit 0
fi

# Tokens that are allowed despite matching a forbidden pattern.
is_allowed() {
    [ -f "$ALLOW" ] || return 1
    grep -qxF "$1" "$ALLOW"
}

# ---- 1. forbidden words, plan IDs, marketing terms, decorative symbols ----
FORBIDDEN='Claude|Anthropic|GPT|Copilot|LLM|agent|prompt|agent-docs|Phase|P0-[0-9]|comprehensive|robust|seamless|powerful|leverage|delve|blazing-fast|cutting-edge'
DECOR='§|✅|❌|⚠️|➡️|✨|👉|🔥'

for f in "${DOCS[@]}"; do
    while IFS= read -r line; do
        [ -z "$line" ] && continue
        for tok in $(printf '%s' "$line" | grep -oiE "$FORBIDDEN" | sort -u); do
            is_allowed "$tok" || fail "$f: forbidden term '$tok'"
        done
        if printf '%s' "$line" | grep -qE "$DECOR"; then
            fail "$f: decorative symbol or section sign -> $line"
        fi
    done < "$f"
done

# ---- 2. emoji --------------------------------------------------------------
for f in "${DOCS[@]}"; do
    if perl -CSD -ne 'if (/[\x{1F000}-\x{1FAFF}\x{2600}-\x{27BF}\x{2B00}-\x{2BFF}]/) { print; exit 1 }' "$f" >/dev/null 2>&1; then
        :
    else
        fail "$f: contains emoji or pictographic characters"
    fi
done

# ---- 3. bilingual structure -------------------------------------------------
for f in "${DOCS[@]}"; do
    case "$f" in
        ./LICENSE|./licenses/*) continue;;
    esac
    grep -q '<a id="english"></a>' "$f" || fail "$f: missing <a id=\"english\"></a>"
    grep -q '<a id="arabic"></a>' "$f" || fail "$f: missing <a id=\"arabic\"></a>"
    grep -q 'dir="rtl"' "$f" || fail "$f: missing Arabic RTL section"
done

# ---- 4. SPDX header ----------------------------------------------------------
for f in "${DOCS[@]}"; do
    head -3 "$f" | grep -q 'SPDX-License-Identifier' \
        || fail "$f: missing SPDX-License-Identifier in first lines"
done

# ---- 5. README-specific ------------------------------------------------------
if [ -f README.md ]; then
    en_sec=$(awk '/<a id="english"><\/a>/{f=1;next} /<a id="arabic"><\/a>/{f=0} f' README.md)
    ar_sec=$(awk '/<a id="arabic"><\/a>/{f=1;next} f' README.md)
    en_h2=$(printf '%s\n' "$en_sec" | grep -c '^## ' || true)
    ar_h2=$(printf '%s\n' "$ar_sec" | grep -c '^## ' || true)
    [ "$en_h2" -eq "$ar_h2" ] || fail "README.md: H2 sections differ EN=$en_h2 AR=$ar_h2"
    en_cb=$(printf '%s\n' "$en_sec" | grep -c '^```' || true)
    ar_cb=$(printf '%s\n' "$ar_sec" | grep -c '^```' || true)
    [ "$en_cb" -eq "$ar_cb" ] || fail "README.md: code fences differ EN=$en_cb AR=$ar_cb"
    badges=$(grep -cE 'shields\.io|badge/' README.md || true)
    [ "$badges" -le 2 ] || fail "README.md: more than two badges ($badges)"
fi

# ---- 6. internal links --------------------------------------------------------
for f in "${DOCS[@]}"; do
    fdir=$(dirname "$f")
    while IFS= read -r link; do
        case "$link" in
            http://*|https://*|mailto:*|'') continue;;
        esac
        [ -e "$ROOT/$fdir/$link" ] || fail "$f: broken internal link -> $link"
    done < <(grep -oE '\]\([^)#]+(#[^)]*)?\)' "$f" \
        | sed -E 's/^\]\(//; s/\)$//; s/#.*$//')
done

# ---- 7. referenced repo paths exist -------------------------------------------
for f in "${DOCS[@]}"; do
    while IFS= read -r tok; do
        case "$tok" in
            \#*|*' '*|*'='*|*'('.*|*'->'*) continue;;
        esac
        case "$tok" in
            *.md|*.mk|*.sh|*.te|*.xml|*.cfg|*.dts|*.dtsi|*.json|*.txt|*.allow|*.yml|*.yaml) ;;
            *) continue;;
        esac
        case "$tok" in
            /*|*://*|vendor/*|out/*|docs/*/index*) continue;;
        esac
        # skip obvious non-paths
        case "$tok" in
            *.*/*.*) ;;  # has slash+extension -> treat as path
            *) continue;;
        esac
        [ -e "$ROOT/$tok" ] || fail "$f: referenced path not found -> $tok"
    done < <(grep -oE '`[^`]+`' "$f" | tr -d '`')
done

# ---- 8. index coverage ---------------------------------------------------------
if [ -f README.md ] && [ -d docs ]; then
    while IFS= read -r d; do
        grep -q "]($d)" README.md || fail "README.md: $d missing from documentation index"
    done < <(find docs -name '*.md' | sort)
fi

if [ "$FAIL" -eq 0 ]; then
    echo "check-docs: all checks passed"
else
    echo "check-docs: failures found"
fi
exit "$FAIL"
