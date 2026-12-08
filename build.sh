#!/bin/sh
# Assemble www/ — the whole of raku.online — from the sources in this repo.
#
#   ./build.sh            build everything
#   ./build.sh tour       build one sub-site only
#
# The engine artifacts (raku.js, rakujs.js, rakujs.wasm) are committed at the
# root of www/ and are never generated here: other people's pages load
# https://raku.online/raku.js by that exact URL, and it resolves rakujs.js and
# rakujs.wasm relative to itself. Nothing may move them.
set -e

ROOT="$(cd "$(dirname "$0")" && pwd)"
WWW="$ROOT/www"

# The learning sections — the tour, the drills, the cookbook, Raku by example
# and Raku Behind the Docs — moved to learn.raku.online on 23 October 2026.
# They are still built here, into learn/, which GitHub Pages does not publish:
# the learning site (RakuPress) serves them, and www/ keeps a redirect page at
# every one of their old addresses (build_redirects), so no link breaks.
LEARN="$ROOT/learn"
LEARN_URL="https://learn.raku.online"
MOVED="tour drills cookbook deep examples"
RAKUPP="${RAKUPP:-rakupp}"
PYTHON="${PYTHON:-python3}"   # the UTF-8 checks only (not_utf8)

# The three files the outside world depends on. Checked after every build so a
# refactor cannot quietly break every embed in the wild.
FROZEN="raku.js rakujs.js rakujs.wasm"

build_theme() {
    echo "theme -> www/theme"
    rm -rf "$WWW/theme"
    mkdir -p "$WWW/theme"
    cp "$ROOT"/theme/* "$WWW/theme/"
}

build_tour() {
    echo "tour -> learn/tour"
    ( cd "$ROOT/sites/tour" && "$RAKUPP" build.raku --clean )
    rm -rf "$LEARN/tour"
    cp -R "$ROOT/sites/tour/out" "$LEARN/tour"
}

# Film: Raku++ Internals, one mechanism per animated episode. The scenes and
# scripts are read from the rakupp checkout (docs/film, or $RAKUPP_FILM); the
# narration audio is sites/film/audio, written there by rakupp's voice.py.
build_film() {
    echo "film -> www/film"
    ( cd "$ROOT/sites/film" && "$RAKUPP" build.raku --clean )
    rm -rf "$WWW/film"
    cp -R "$ROOT/sites/film/out" "$WWW/film"
}

# Pace: the history of Raku++ in chapters. Its charts read out/data.json, which
# build.raku cuts from the spec dashboard's data, so the two plot the same history.
build_pace() {
    echo "pace -> www/pace"
    ( cd "$ROOT/sites/pace" && "$RAKUPP" build.raku --clean )
    rm -rf "$WWW/pace"
    cp -R "$ROOT/sites/pace/out" "$WWW/pace"
}

# Lineage: what other languages took from the Perl 6 design, one page per
# section of sites/lineage/src/report.md, with src/evidence saying what each
# source says.
build_lineage() {
    echo "lineage -> www/lineage"
    ( cd "$ROOT/sites/lineage" && "$RAKUPP" build.raku --clean )
    rm -rf "$WWW/lineage"
    cp -R "$ROOT/sites/lineage/out" "$WWW/lineage"
}

build_faq() {
    echo "faq -> www/faq"
    ( cd "$ROOT/sites/faq" && "$RAKUPP" build.raku --clean )
    rm -rf "$WWW/faq"
    cp -R "$ROOT/sites/faq/out" "$WWW/faq"
}

# The cookbook's programs talk to database servers and other things a browser
# cannot reach, so its pages are static — no editors, and nothing is run at
# build time. What the pages claim was run was run before they were written.
build_cookbook() {
    echo "cookbook -> learn/cookbook"
    ( cd "$ROOT/sites/cookbook" && "$RAKUPP" build.raku --clean )
    rm -rf "$LEARN/cookbook"
    cp -R "$ROOT/sites/cookbook/out" "$LEARN/cookbook"
}

build_book() {
    echo "book -> www/book"
    ( cd "$ROOT/sites/book" && "$RAKUPP" build.raku --clean )
    rm -rf "$WWW/book"
    cp -R "$ROOT/sites/book/out" "$WWW/book"
}

# Raku Behind the Docs is built and verified in its own repository
# (github.com/ash/raku-behind-the-docs): that build runs every example on both
# Rakudo and Raku++, which this one cannot, so its finished site is only copied
# in here. Everywhere without that checkout the committed learn/deep is the site.
build_deep() {
    DEEP_SRC="${RAKU_DEEP:-/Users/ash/Books/All Corners of Raku}"
    if [ ! -f "$DEEP_SRC/out/index.html" ]; then
        echo "deep: no built book at $DEEP_SRC/out — keeping the committed learn/deep"
        return 0
    fi
    echo "deep -> learn/deep"
    rm -rf "$LEARN/deep"
    cp -R "$DEEP_SRC/out" "$LEARN/deep"
}

# The handbook's examples need the modules they document to be INSTALLED, so
# --verify is not part of the ordinary build: a machine without the store would
# fail a build that has nothing wrong with it. Run it before publishing:
#   ( cd sites/modules && rakupp build.raku --verify --oracle=rakudo )
# (Lived at /ecosystem until 2026-08-26; www/ecosystem now holds redirect stubs
# so old links keep resolving — "ecosystem" unqualified was too easy to read as
# this handbook when it now names the system around Raku++ itself.)
build_modules() {
    echo "modules -> www/modules"
    ( cd "$ROOT/sites/modules" && "$RAKUPP" build.raku --clean )
    rm -rf "$WWW/modules"
    cp -R "$ROOT/sites/modules/out" "$WWW/modules"
}

build_spec() {
    echo "spec -> www/spec"
    ( cd "$ROOT/sites/spec" && "$RAKUPP" build.raku --clean && "$RAKUPP" rules.raku && "$RAKUPP" cases.raku )
    rm -rf "$WWW/spec"
    cp -R "$ROOT/sites/spec/out" "$WWW/spec"
}

# The example gallery never runs the programs here: their outputs are captured
# separately (rakupp build.raku --capture, in sites/examples) and committed, so
# an ordinary build is deterministic and runs nothing.
build_examples() {
    echo "examples -> learn/examples"
    ( cd "$ROOT/sites/examples" && "$RAKUPP" build.raku --clean )
    rm -rf "$LEARN/examples"
    cp -R "$ROOT/sites/examples/out" "$LEARN/examples"
}

# One generator, three sections: the showcase, live/ beside it (two pages — not
# worth a generator of its own), and the /in-use/ hub they both hang off. The
# hub was hand-written HTML until its adoptions list arrived: that list is
# rakupp's live/ADOPTIONS.md, synced in like every other README here, so it has
# to be generated to stay in step. So are /in-use/blog/, /in-use/mentions/ and
# /in-use/talks/, from rakupp's BLOG.md, MENTIONS.md and TALKS.md. Run
# sites/showcase/sync.sh first.
build_showcase() {
    echo "showcase -> www/showcase + www/live + www/in-use + www/news"
    ( cd "$ROOT/sites/showcase" && "$RAKUPP" build.raku --clean )
    rm -rf "$WWW/showcase" "$WWW/live" "$WWW/in-use" "$WWW/news"
    cp -R "$ROOT/sites/showcase/out/showcase" "$WWW/showcase"
    cp -R "$ROOT/sites/showcase/out/live" "$WWW/live"
    cp -R "$ROOT/sites/showcase/out/in-use" "$WWW/in-use"
    cp -R "$ROOT/sites/showcase/out/news" "$WWW/news"
}

# The grid is built from the Rakugrid checkout, which only exists on the machine
# that refreshes the data. Everywhere else the committed www/grid snapshot is the
# site, and skipping the rebuild is correct, not a failure.
build_grid() {
    GRID_SRC="${RAKUGRID:-/Users/ash/rakugrid}"
    if [ ! -d "$GRID_SRC" ]; then
        echo "grid: no Rakugrid checkout at $GRID_SRC — keeping the committed www/grid"
        return 0
    fi
    echo "grid -> www/grid"
    ( cd "$ROOT/sites/grid" && "$RAKUPP" build.raku --clean --grid="$GRID_SRC" )
    rm -rf "$WWW/grid"
    cp -R "$ROOT/sites/grid/out" "$WWW/grid"
}

# Rakumap is another build-time data source. Only its committed fixture corpus
# is published; large ignored campaign output never reaches the site.
build_map() {
    MAP_SRC="${RAKUMAP:-/Users/ash/rakumap}"
    if [ ! -d "$MAP_SRC" ]; then
        echo "map: no Rakumap checkout at $MAP_SRC — keeping the committed www/map"
        return 0
    fi
    echo "map -> www/map"
    ( cd "$ROOT/sites/map" && "$RAKUPP" build.raku --clean --map="$MAP_SRC" )
    rm -rf "$WWW/map"
    cp -R "$ROOT/sites/map/out" "$WWW/map"
}

# Every /theme/ asset any page asks for must actually exist. The generators
# reference assets by name, so adding a <script> without adding the file ships
# a 404 that no page-existence check would catch.
check_theme_refs() {
    missing=0
    for a in $(grep -rho '/theme/[A-Za-z0-9._-]*' "$WWW" "$LEARN" --include='*.html' | sort -u); do
        [ -s "$WWW$a" ] || { echo "missing asset: www$a" >&2; missing=1; }
    done
    [ "$missing" = 0 ] || exit 1
    echo "check: every referenced theme asset is present"
}

# Every page must carry the site bar, or a section quietly becomes a dead end.
# The learning sections carry it too: the learning site puts its own bar in
# place of this script, so a page without it would get no bar there either.
check_shell() {
    missing=""
    for page in "$WWW/index.html" "$WWW/play/index.html" "$WWW/play/dom/index.html" \
                "$WWW/rakupp/index.html" "$WWW/embed/index.html" "$WWW/embed/js/index.html" \
                "$WWW/embed/spreadsheets/index.html" \
                "$WWW/install/index.html" \
                "$WWW/spec/index.html" "$WWW/spec/rules/index.html" \
                "$WWW/faq/index.html" "$WWW/book/index.html" "$WWW/lineage/index.html" \
                "$WWW/modules/index.html" "$WWW/grid/index.html" "$WWW/map/index.html" \
                "$WWW/in-use/index.html" \
                "$WWW/showcase/index.html" "$WWW/live/index.html" \
                $(for s in $MOVED; do printf '%s ' "$LEARN/$s/index.html"; done); do
        [ -f "$page" ] || { missing="$missing ${page#$ROOT/}(absent)"; continue; }
        grep -q 'theme/shell.js' "$page" || missing="$missing ${page#$ROOT/}"
    done
    # Film is built only for local preview (see .gitignore), so a checkout
    # without it is fine; where it is built, it needs the bar like the rest.
    if [ -f "$WWW/film/index.html" ]; then
        grep -q 'theme/shell.js' "$WWW/film/index.html" || missing="$missing www/film/index.html"
    fi
    [ -z "$missing" ] || { echo "pages without the site bar:$missing" >&2; exit 1; }
    echo "check: every section carries the site bar"
}

check_frozen() {
    for f in $FROZEN; do
        [ -s "$WWW/$f" ] || { echo "FROZEN FILE MISSING: www/$f" >&2; exit 1; }
    done
    echo "check: the frozen engine URLs are intact ($FROZEN)"
    check_excel_engine
    check_sheets_engine
}

# The Google Sheets download, written by the same sync, cannot be compared
# byte for byte — its engine is gzip and base64 inside .gs files — so the
# sync names the engine in the zip's comment and this compares that.
check_sheets_engine() {
    zip="$WWW/embed/spreadsheets/raku-google-sheets.zip"
    [ -f "$zip" ] || return 0
    want=$(shasum -a 256 "$WWW/rakujs.wasm" | cut -d' ' -f1)
    unzip -z "$zip" | grep -q "rakujs.wasm sha256 $want" \
        || { echo "www/embed/spreadsheets/raku-google-sheets.zip is not built from www/rakujs.wasm: run sites/spreadsheets/sync.sh" >&2; exit 1; }
    echo "check: the Google Sheets download carries the site's engine"
}

# The Excel add-in (www/embed/excel/, written by sites/spreadsheets/sync.sh)
# carries a copy of the engine, so it has to be rebuilt whenever www/rakujs.*
# is replaced. A release that forgets would leave spreadsheets on the old
# engine while /play/ moved on, and nothing else would notice.
check_excel_engine() {
    [ -d "$WWW/embed/excel" ] || return 0
    for f in rakujs.js rakujs.wasm; do
        cmp -s "$WWW/$f" "$WWW/embed/excel/$f" \
            || { echo "www/embed/excel/$f is not www/$f: run sites/spreadsheets/sync.sh" >&2; exit 1; }
    done
    grep -q 'https://raku.online/embed/excel/' "$WWW/embed/excel/manifest.xml" \
        || { echo "www/embed/excel/manifest.xml does not point at https://raku.online/embed/excel/" >&2; exit 1; }
    echo "check: the Excel add-in runs the site's engine"
}

# No page may link to a sub-site's old root-absolute paths. Both generators take
# a base from their site.raku; this catches a regression in that plumbing.
check_no_stray_absolutes() {
    stray=$(grep -rhoE '(href|src)="/[a-z0-9-]+' "$LEARN/tour" "$WWW/spec" "$WWW/faq" "$LEARN/cookbook" "$WWW/book" "$LEARN/deep" "$WWW/modules" "$WWW/grid" "$WWW/pace" "$WWW/lineage" "$WWW/film" "$WWW/map" "$LEARN/examples" "$WWW/showcase" "$WWW/live" "$WWW/in-use" "$WWW/news" --include='*.html' 2>/dev/null \
            | sed 's/.*="//' | sort -u \
            | grep -vE '^/(tour|spec|grid|pace|lineage|film|map|faq|cookbook|book|deep|modules|ecosystem|theme|play|rakupp|embed|builder|demo|examples|showcase|live|in-use|news|install|raku|slides)$' || true)
    [ -z "$stray" ] || { echo "links escaping their base: $stray" >&2; exit 1; }
    echo "check: no sub-site link escapes its base"
    check_no_unexpanded_base
}

# A page body written as a NON-interpolating heredoc keeps `{$BASE}` as literal
# text. Such a link resolves relative to the page and 404s — the conformance and
# dashboard pages both shipped one. page-shell substitutes it now; this makes
# sure nothing slips past that again.
check_no_unexpanded_base() {
    leaked=$(grep -rl '{\$BASE}' "$WWW" --include='*.html' 2>/dev/null || true)
    [ -z "$leaked" ] || { echo "unexpanded {\$BASE} in: $leaked" >&2; exit 1; }
    echo "check: no unexpanded {\$BASE} in any page"
}

case "${1:-all}" in
    theme)     build_theme ;;
    tour)      build_tour ;;
    spec)      build_spec ;;
    grid)      build_grid ;;
    map)       build_theme; build_map ;;
    faq)       build_faq ;;
    pace)      build_pace ;;
    lineage)   build_lineage ;;
    film)      build_film ;;
    cookbook)  build_cookbook ;;
    book)      build_book ;;
    deep)      build_deep ;;
    modules)   build_modules ;;
    examples)  build_examples ;;
    showcase)  build_showcase ;;
    all)   build_theme; build_tour; build_spec; build_grid; build_map; build_faq; build_pace; build_lineage; build_film; build_cookbook; build_book; build_deep; build_modules; build_examples; build_showcase ;;
    *)     echo "usage: $0 [all|theme|tour|spec|grid|pace|lineage|film|map|faq|cookbook|book|deep|modules|examples|showcase]" >&2; exit 2 ;;
esac

# The ?v= cache tag, hashed over every versioned engine asset, so browsers
# refetch worker.js / rakujs.{js,wasm} / examples.js exactly when one of them
# changes — examples can change without a new interpreter build.
#
# raku.js passes the tag to the engine it importScripts, so embedded editors on
# other people's sites refetch on a new release too. That is why raku.js is
# stamped alongside the playground's own page, and why this has to happen on
# every build rather than at publish time: what is committed must already be
# what gets served.
stamp_cache_tag() {
    # LC_ALL=C on every sed below: these regexes are pure ASCII (/theme/ paths,
    # ?v=<hex>, "/raku.js), so byte semantics are what we want — and one
    # generated page under out/rules/ contains a truncated multi-byte character,
    # which makes BSD sed abort with "RE error: illegal byte sequence" for
    # anyone whose locale is UTF-8. Under LC_ALL=C sed passes the bytes through
    # untouched instead of validating them. (The truncated character is a
    # separate bug in the operator-matrix cell — see tools/matrix.raku.)
    tag=$(cat "$WWW"/rakujs.wasm "$WWW"/rakujs.js \
              "$WWW"/play/examples.js "$WWW"/play/worker.js | md5 -q | cut -c1-8)
    LC_ALL=C sed -i '' -E "s/\?v=[0-9a-f]{8}/?v=$tag/g" "$WWW"/play/index.html "$WWW"/play/dom/index.html "$WWW"/raku.js "$WWW"/editors/lsp/index.html
    echo "cache tag: ?v=$tag"

    # The language-server client (editors/lsp/: client, worker, reference) has
    # its own tag, l=, so changing it never re-tags the 13 MB engine for every
    # embed. Its worker gets both: v= for the engine it loads, l= for itself.
    ltag=$(cat "$WWW"/editors/lsp/client.js "$WWW"/editors/lsp/worker.js \
               "$WWW"/editors/lsp/reference.md | md5 -q | cut -c1-8)
    LC_ALL=C sed -i '' -E "s/(['?&])l=[0-9a-f]{8}/\1l=$ltag/g" \
        "$WWW"/play/index.html "$WWW"/editors/lsp/index.html
    echo "language-server tag: l=$ltag"

    # The drills ship their own JS and CSS and had no tag at all, so a returning
    # visitor kept running whatever they cached the first time. Their own hash,
    # since they change independently of the engine.
    dtag=$(cat "$LEARN"/drills/js/*.js "$LEARN"/drills/css/*.css "$LEARN"/drills/data/*.js \
           | md5 -q | cut -c1-8)
    LC_ALL=C sed -i '' -E "s/\?v=[0-9a-f]{8}/?v=$dtag/g" "$LEARN"/drills/index.html
    echo "drills cache tag: ?v=$dtag"

    # The shared theme, tagged once for the whole site. The generators used to
    # stamp /theme/ references with their own per-site version, so the identical
    # shell.js was fetched twice under two URLs — which defeats the point of
    # putting everything on one origin. Pages that are not generated had no tag
    # at all. One hash over theme/, applied to every page, fixes both.
    ttag=$(cat "$WWW"/theme/* | md5 -q | cut -c1-8)
    find "$WWW" "$LEARN" -name '*.html' -print0 | LC_ALL=C xargs -0 sed -i '' -E \
        "s|(/theme/[A-Za-z0-9._-]+)(\?v=[0-9a-f]{8})?|\1?v=$ttag|g"
    echo "theme cache tag: ?v=$ttag"

    # The conformance map's DATA, re-tagged after the theme pass above. That pass
    # gives /theme/conformance.js the theme hash, and conformance.js busts
    # /spec/roast-map.json with whatever tag it was itself loaded under — so a
    # run that refreshed only the snapshot left both URLs byte-identical and
    # every returning visitor kept the PREVIOUS snapshot out of their browser
    # cache. Deploying a new Roast run then changed nothing for anyone who had
    # already seen the page. Fold the data into this one script's tag so the tag
    # follows the bytes it protects; the extra re-fetch of a 4 KB script when the
    # data moves is the point, not a cost.
    ctag=$(cat "$WWW"/theme/conformance.js "$WWW"/spec/roast-map.json | md5 -q | cut -c1-8)
    LC_ALL=C sed -i '' -E "s|(/theme/conformance\.js)(\?v=[0-9a-f]{8})?|\1?v=$ctag|g" \
        "$WWW"/spec/conformance/index.html
    echo "conformance data tag: ?v=$ctag"

    # raku.js as our own pages load it. The URL itself never changes — other
    # people's pages depend on the bare path — but ours can carry a tag so a new
    # embed script reaches our readers without waiting for a cache to expire.
    # Hashed after the stamping above, since that rewrites raku.js.
    rtag=$(md5 -q "$WWW"/raku.js | cut -c1-8)
    find "$WWW" "$LEARN" -name '*.html' -print0 | LC_ALL=C xargs -0 sed -i '' -E \
        "s|(\"/raku\.js)(\?v=[0-9a-f]{8})?\"|\1?v=$rtag\"|g"
    echo "raku.js cache tag: ?v=$rtag"
}
# Every page of a moved section leaves a page at its old address that sends
# the reader on: a meta refresh for any browser, a script that keeps the
# #fragment (a meta refresh drops it), and the canonical address for crawlers.
# Like the /ecosystem/ stubs, they carry no site bar and stay out of the
# sitemap.
build_redirects() {
    for s in $MOVED; do
        rm -rf "${WWW:?}/$s"
        ( cd "$LEARN" && find "$s" -name index.html ) | while read -r page; do
            path="/${page%index.html}"
            to="$LEARN_URL$path"
            mkdir -p "$WWW$path"
            cat > "$WWW${path}index.html" <<EOF
<!DOCTYPE html>
<html lang="en">
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta http-equiv="refresh" content="0; url=$to">
<link rel="canonical" href="$to">
<title>Moved to learn.raku.online$path</title>
<script>location.replace('$to' + location.search + location.hash)</script>
<p>This page lives at <a href="$to">learn.raku.online$path</a> now.</p>
</html>
EOF
        done
    done
    n=$(for s in $MOVED; do find "$WWW/$s" -name index.html; done | wc -l | tr -d ' ')
    echo "redirects: $n pages in www/ send readers to $LEARN_URL"
}

# raku.online's own pages link to the moved sections at their new addresses,
# not through the redirects. The generators still write /tour/ and the rest,
# so this runs after every build.
relink_learn() {
    moved=$(echo $MOVED | tr ' ' '|')
    find "$WWW" -name '*.html' -print0 | LC_ALL=C xargs -0 sed -i '' -E \
        "s,(href|src)=\"/($moved)([/\"#?]),\1=\"$LEARN_URL/\2\3,g"
    echo "links: raku.online's pages point to $LEARN_URL for $MOVED"
}

build_redirects
relink_learn
stamp_cache_tag

# One URL per page, so a crawler does not have to discover the site by walking
# it — and robots.txt to say where the map is. Every index.html is a page;
# the redirect stubs (old /ecosystem/ addresses) declare themselves with a
# meta refresh and are left out, since their canonical target is already in.
build_sitemap() {
    {
        echo '<?xml version="1.0" encoding="UTF-8"?>'
        echo '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">'
        # www/film is built for local preview only (see .gitignore), so no URL.
        find "$WWW" -path "$WWW/film" -prune -o -name index.html -print | LC_ALL=C sort | while read -r f; do
            grep -qi 'http-equiv="refresh"' "$f" && continue
            rel="${f#"$WWW"/}"
            echo "  <url><loc>https://raku.online/${rel%index.html}</loc></url>"
        done
        echo '</urlset>'
    } > "$WWW/sitemap.xml"
    printf 'User-agent: *\nAllow: /\n\nSitemap: https://raku.online/sitemap.xml\n' \
        > "$WWW/robots.txt"
    echo "sitemap: $(grep -c '<loc>' "$WWW/sitemap.xml") URLs -> www/sitemap.xml (+ robots.txt)"
}
build_sitemap

# Links a script assembles at runtime are invisible to the HTML checks above,
# and they are where the base prefix keeps getting forgotten — the tour's
# Continue button and the spec's data fetches were both missed this way. Any
# absolute path built in theme JS must be prefixed with a published base.
check_runtime_urls() {
    # shell.js is exempt: the site bar spans the whole origin, so its links to
    # /play/, /tour/ and the rest are meant to be root-absolute.
    files=$(ls "$ROOT"/theme/*.js | grep -v '/shell\.js$')
    bad=$(grep -nE "(href|location\.href|fetch\()[^;]*['\"]/" $files \
          | grep -v '__SITE_BASE' | grep -v '__SEARCH_INDEX' | grep -v 'BASE *+' || true)
    [ -z "$bad" ] || {
        echo "absolute URLs built in theme JS without a base:" >&2
        echo "$bad" >&2
        exit 1
    }
    echo "check: runtime-built URLs carry a base"
}
check_runtime_urls

check_frozen
check_shell
check_theme_refs
check_no_stray_absolutes
# The files named on stdin (NUL-separated) that are not valid UTF-8, one per
# line. Python rather than iconv: macOS's iconv fails on some valid pages with
# "Inappropriate ioctl for device", file argument or stdin alike, which failed
# every build on a clean tree. No `|| true` after it: a validator that cannot
# run must stop the build, not pass every page.
not_utf8() {
    "$PYTHON" -I -c '
import sys
for path in sys.stdin.buffer.read().split(b"\0"):
    if not path:
        continue
    try:
        open(path, "rb").read().decode("utf-8")
    except UnicodeDecodeError:
        print(path.decode("utf-8", "replace"))
'
}

# JSON the client fetches carries URLs baked in at generation time, so a
# missing base here shows up only as a 404 when someone clicks a search hit.
check_json_urls() {
    bad=$(grep -ohE '"u":"/[a-z0-9-]+/' "$WWW"/spec/search-index.json "$WWW"/spec/rules/search-index.json 2>/dev/null \
          | sort -u | grep -v '^"u":"/spec/' || true)
    [ -z "$bad" ] || { echo "search index URLs missing their base: $bad" >&2; exit 1; }
    echo "check: search index URLs carry their base"

    # A page that is not valid UTF-8 is what made the sed above abort in the
    # first place, and it also reaches readers as a replacement character. Fail
    # the build rather than ship it.
    bad=$(find "$WWW" -name '*.html' -print0 | not_utf8)
    [ -z "$bad" ] || { echo "pages that are not valid UTF-8: $bad" >&2; exit 1; }
    echo "check: every page is valid UTF-8"
}
check_json_urls

# The grid's data files carry whatever the engines under test ever printed; the
# generator folds invalid bytes and raw control characters into escapes, and
# this catches a regression in that folding before it ships.
check_grid_data() {
    [ -d "$WWW/grid/data" ] || return 0
    bad=$(find "$WWW/grid/data" -name '*.json' -print0 | not_utf8)
    [ -z "$bad" ] || { echo "grid data that is not valid UTF-8: $bad" >&2; exit 1; }
    ctrl=$(printf '[\001-\010\013\014\016-\037]')
    bad=$(LC_ALL=C grep -rlE "$ctrl" "$WWW/grid/data" 2>/dev/null || true)
    [ -z "$bad" ] || { echo "grid data with raw control bytes: $bad" >&2; exit 1; }
    echo "check: grid data is valid UTF-8 with no raw control bytes"
}
check_grid_data

echo "www/ assembled."
