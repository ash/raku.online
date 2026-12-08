# raku.online

The whole of [raku.online](https://raku.online/) — a playground, a showcase
of projects, a FAQ, a module handbook and the Raku++ specification, all on one
origin and all running the same interpreter in the visitor's browser.

The learning sections — the tour, the drills, the cookbook, Raku by example
and Raku Behind the Docs — are built here too, but published at
[learn.raku.online](https://learn.raku.online/): see
[The learning sections](#the-learning-sections).

The interpreter is [Raku++](https://github.com/ash/rakupp), a Raku
implementation in C++17, compiled to WebAssembly as
[Raku.js](https://github.com/ash/rakupp/blob/main/rakujs/README.md). No code is
sent anywhere: programs execute in a Web Worker on the visitor's machine, and
the site is static files.

The playground's dropdown includes **language showcases** — whole interpreters
(Lisp, Forth, JS/TS, Perl, Python) that run other languages in the browser. How
a Python program interpreted by a Raku program interpreted by a WebAssembly C++
program still runs in a fraction of a second:
[**Interpreters all the way down**](https://github.com/ash/rakupp/blob/main/rakujs/STACKED-INTERPRETERS.md).

## The site

| URL | What it is | Source |
|---|---|---|
| `/` | The front page: what Raku++ is, with live editors | `www/index.html` |
| `/install/` | Every way to get it, and every supported platform | `www/install/` |
| `/install.sh` | The Unix engine installer the front page and `/install/` tell people to pipe into `sh`. A **byte copy** of `rakupp/tools/install.sh` — never edit it here; copy it over and push, and the rakupp repo's `installer-copy` CI job compares the two | `www/install.sh` |
| `/install-windows.ps1` | The Windows engine installer, the same way: the front page and `/install/` tell people to pipe it into `iex`. A **byte copy** of `rakupp/tools/install-windows.ps1` — never edit it here; copy it over and push, and the same `installer-copy` job compares the two | `www/install-windows.ps1` |
| `/play/` | The full playground | `www/play/` |
| `/play/dom/` | The DOM playground: an HTML editor, a Raku editor and the page they make, with its console. The Raku is compiled to JavaScript in the browser (the engine's `rakupp_to_js`) and runs in a sandboxed iframe, so `use js` reaches a real DOM. Adapted from `rakupp/rakujs/playground/dom.html` — change it there and copy it over, keeping the site bar, the `/play/worker.js` path and its `?v=` tag | `www/play/dom/` |
| `/in-use/` | The Raku language, in use — adoptions (software other people built on Raku++) above the three sections below, and a card each for the blog, mentions and talks; the "In use" tab's home | generated from `sites/showcase/` |
| `/in-use/adoptions/` | The adoptions list in full — rendered from `rakupp/live/ADOPTIONS.md`, synced in like every other README here | generated from `sites/showcase/` |
| `/in-use/blog/` | Our own posts, on andrewshitov.com and dev.to — rendered from `rakupp/BLOG.md`, synced the same way | generated from `sites/showcase/` |
| `/in-use/mentions/` | What other people wrote about Raku++ — rendered from `rakupp/MENTIONS.md`, synced the same way | generated from `sites/showcase/` |
| `/news/` | Raku++ news: a short report of each week's developments, newest in full on top, one page per week at `/news/YYYY-MM-DD/` — rendered from `rakupp/news/`, synced the same way. The same report goes to the Raku Weekly | generated from `sites/showcase/` |
| `/in-use/talks/` | Conference talks, upcoming and past — rendered from `rakupp/TALKS.md`, synced the same way | generated from `sites/showcase/` |
| `/examples/` | Moved to learn.raku.online/examples/ — redirect pages here; built into `learn/examples` from `sites/examples/` | `learn/` |
| `/showcase/` | The showcase — one page per `rakupp/showcase` project, from its README | generated from `sites/showcase/` |
| `/live/` | Software that already existed — ecosystem tools run unmodified under Raku++ | generated from `sites/showcase/` |
| `/tour/` | Moved to learn.raku.online/tour/ — redirect pages here; built into `learn/tour` from `sites/tour/` | `learn/` |
| `/drills/` | Moved to learn.raku.online/drills/ — a redirect page here; the drills themselves are `learn/drills/` | `learn/` |
| `/spec/` | The Raku++ specification | generated from `sites/spec/` |
| `/spec/rules/` | Raku Rules — the exhaustive rulebook | generated from `sites/spec/` |
| `/spec/cases/` | Raku Cases — rules found by fixing, one sentence each, from the headers of rakupp's regression tests, with what Raku++ and Rakudo each said about each test. The data is `sites/spec/src/data/cases.tsv`, written in rakupp | generated from `sites/spec/` |
| `/grid/` | Rakugrid, browsable — every recorded test on every engine, with the divergences, rulings and crashes | generated from `sites/grid/` |
| `/map/` | Rakumap’s generated programs, grouped by topic, each showing what Rakudo and Raku++ printed and whether they agree. The outputs come from `rakupp build.raku --record` (committed as `sites/map/src/results.raku`); re-record when the corpus or the engine changes | generated from `sites/map/` |
| `/faq/` | Task-shaped answers to common questions, including what 6.e adds to 6.d | generated from `sites/faq/` |
| `/cookbook/` | Moved to learn.raku.online/cookbook/ — redirect pages here; built into `learn/cookbook` from `sites/cookbook/` | `learn/` |
| `/book/` | *Raku++ Internals* — the compiler book, plus its PDF | generated from `sites/book/` |
| `/lineage/` | Lineage — what other languages took from the Perl 6 design after 2000, one page per section of the report in `sites/lineage/src/report.md`, written here with its research notes in `sites/lineage/src/notes/`. Under each claim, "What the sources say" gives every cited source in our words, or as a quotation where its exact wording has been added to `sites/lineage/src/evidence/` | generated from `sites/lineage/` |
| `/film/` | **Not published yet** (`www/film/` is in `.gitignore` and the tab is out of the site bar while the narration is reworked). Short narrated films, one per mechanism of the interpreter (the pad, errors without C++ throws, big integers, gather as a coroutine). Scenes, scripts and subtitles come from `rakupp/docs/film`; the narration audio lives here, in `sites/film/audio/` | generated from `sites/film/` |
| `/modules/` | The module handbook — one page per raku.land distribution Raku++ installs, tests and runs | generated from `sites/modules/` |
| `/modules/ecosystem/` | Every distribution in the REA index and how each one ran under Raku++ | generated from `sites/modules/` |
| `/rakupp/` | What Raku++ is | `www/rakupp/` |
| `/bindings/` | The Bindings tab: Raku inside Python (`pip install rakulang`, ready), the Wolfram Language (the RakuppLink paclet), and previews for JavaScript, Go, Rust and C++, each linking its guide in `rakupp/bindings` | `www/bindings/` |
| `/editors/` | The Editors tab: Raku++ in VS Code (the DeepSoft.rakupp extension on the Marketplace), Emacs, Neovim, WordPress, Jupyter, the Wolfram Language (the RakuppLink paclet) and AI agents, each linking its guide in rakupp | `www/editors/` |
| `/arduino/` | The Arduino tab: a Raku program on a simulated board, then as a sketch for the Arduino IDE — blink, tables computed while building, the Uno R4 WiFi's LED matrix, and what Rakudo says with the stub modules. The long form is `rakupp/examples/arduino/README.md`, with every program | `www/arduino/` |
| `/microbit/` | The micro:bit tab: a Raku program on a simulated BBC micro:bit, by MicroPython's names — the course's tilt program, pictures, buttons and sensors, the steps from the C++ to the `.hex` on the board, and what Rakudo says with the stub module. The long form is `rakupp/examples/microbit/README.md`, with every program | `www/microbit/` |
| `/embed/` | How to embed `raku.js` | `www/embed/` |
| `/embed/wordpress/` | Raku Snippets, the WordPress plugin, and its `raku-snippets.zip`. The zip is built by `sites/wordpress/zip.sh` from `rakupp/editors/wordpress` — never edit it here; change the plugin there and re-run the script | `www/embed/wordpress/` |
| `/builder/` | Paste code → copy an embed snippet | `www/builder/` |
| `/demo/` | Every embed pattern, side by side | `www/demo/` |
| `/slides/` | The 13-slide deck, plus its PDF export | `www/slides/` — copied from `rakupp/presentation/` |

Every example on a module page is also a FILE, under [`examples/`](examples/) at
the root of this repository, so it can be cloned and run rather than copied out
of a page. Those files are generated from the pages, and `--verify` runs the
FILES — so what is checked is exactly what a reader gets.

One origin means the ~6 MB WebAssembly interpreter is downloaded once for all
of them, `localStorage` is shared, and the sections can link to each other.

### Live mode

The **Live** checkbox next to ▶ Run re-runs the program 400 ms after typing
stops, so the output pane always shows what the source in front of you does.
The whole program is re-run each time — a typical example is a few milliseconds
of WebAssembly, well under the debounce, so there is nothing to make incremental.

What makes it usable to type into:

- output is **double-buffered** — the pane only changes when a run finishes, so
  a half-written line never blanks it or flashes a parse error mid-word;
- every live run is on a **2-second watchdog** — a runaway loop is killed (the
  worker is terminated, as with Stop) and whatever it printed is still shown;
- **two watchdog kills in a row switch the mode off**, with a note saying so,
  since re-killing the worker on every keystroke of a genuinely long program
  helps nobody. Press ▶ Run to run that program in full.

The setting is remembered in `localStorage` (`rakujs-live`).

### Docs

The **Docs** checkbox links everything in the program to its page on
[docs.raku.org](https://docs.raku.org): keywords, routines and methods,
operators, types, special variables, quoting forms and regex constructs. It is
`rakupp --doc-links` (rakupp's
[CLI.md](https://github.com/ash/rakupp/blob/main/docs/guide/CLI.md#linking-a-program-to-its-documentation---doc-links)),
the same C++ in the same engine:

- the editor underlines each construct that has a page — dashed where the type
  of a method's invocant is not known without running the program, so the link
  is to the page listing every type's version; grey for the program's own subs,
  methods, classes and constants;
- a **Docs** panel under the output names the construct under the cursor and
  links its page, then lists every page, grouped (syntax, types, routines,
  operators, variables, the program's own declarations), with the lines that
  use each — a line number selects that use in the editor;
- **⌘-click** (Ctrl-click) a construct opens its page. With Check on, ⌘-click
  on one of the program's own names is still go to definition.

Nothing runs and nothing is fetched: the playground's worker answers from
`rakupp_doc_links()`, with a copy of the docs site's index compiled into the
engine. The links follow edits a quarter-second after typing stops; a request
made while a program runs waits for it.

The checkbox shows only when the engine has `rakupp_doc_links`: one built from
rakupp after the v5.6.3 tag, as `www/rakujs.*` is (v5.10.0's). With an older engine it
stays hidden and the page is as it was. `&docs=1` in a link turns it on for
that visit; the setting is remembered in `localStorage` (`raku-play-docs`).

## Layout

```
theme/            one stylesheet system for the whole site
  base.css          everything shared
  showroom.css      the front page's own layer, loaded after base on / and /install/
  spec.css          the spec's own layer, loaded after base on /spec pages
  rules.css         the rulebook's layer
  shell.js/.css     the site bar, injected on every page
  boot.js           theme resolution, before first paint
  *.js              search, charts, conformance, tour behaviour

www/              what gets published, verbatim
  index.html        /
  raku.js           FROZEN — other people's pages load this exact URL
  rakujs.js         FROZEN — raku.js resolves it relative to itself
  rakujs.wasm       FROZEN — located via locateFile, same base
  play/             the playground (index.html, worker.js, examples.js)
  rakupp/ embed/ builder/ demo/
  spec/ grid/ map/ faq/ book/ modules/ lineage/   generated by build.sh — do not edit by hand
  tour/ drills/ cookbook/ deep/ examples/   redirect pages, written by build.sh
  theme/

learn/            the learning sections, published at learn.raku.online, not here
  drills/           hand-written, like play/
  tour/ cookbook/ deep/ examples/   generated by build.sh — do not edit by hand

sites/            sources for the generated sub-sites
  tour/             build.raku + src/, emits out/
  spec/             build.raku + rules.raku + src/, emits out/
  map/              build.raku + config, reads Rakumap fixtures and emits out/
  faq/              build.raku + src/, emits out/ — articles synced by sync.sh
                    from rakupp/docs/guide/faq, which is where they are written
  book/             build.raku + src/, emits out/ — chapters and the PDF synced
                    by sync.sh from rakupp/docs/book
  lineage/          build.raku + src/, emits out/ — the report (src/report.md),
                    its research notes (src/notes/) and src/evidence/ (what
                    each cited source says) are all written here
  modules/          build.raku + src/, emits out/ — one Markdown file per module
                    under src/modules/, written here rather than synced.
                    Also writes examples/<module>/*.raku at the repo root

examples/         every module-page example as a runnable file — generated by
                  the handbook build, committed, and run by its --verify

build.sh          assembles www/ and checks it
```

`sites/tour` and `sites/spec` were separate repositories
(`ash/raku-tour`, `ash/raku-spec`) and came in with `git subtree`, so their
history is intact.

## Building

```sh
./build.sh              # everything
./build.sh tour         # one sub-site
./build.sh spec
./build.sh map
./build.sh faq
./build.sh book
./build.sh modules
./build.sh theme

# the FAQ articles live in the rakupp repo; re-sync after editing them there
./sites/faq/sync.sh ~/raku++

# the book, likewise — chapters and the built PDF
./sites/book/sync.sh ~/raku++

# the films read their scenes and scripts straight from rakupp/docs/film (or
# $RAKUPP_FILM); the audio is sites/film/audio, written by rakupp's
# docs/film/tools/voice.py. The build stops if a script and its audio disagree.
./build.sh film

# the handbook's examples need the modules INSTALLED, so they are checked on
# demand rather than on every build — run this before publishing a change
( cd sites/modules && rakupp build.raku --verify --oracle=rakudo )

# and re-check what the pages claim about versions and test suites
( cd sites/modules && rakupp build.raku --probe )
```

It needs `rakupp` on `PATH` (override with `RAKUPP=/path/to/rakupp`) because
the generators are written in Raku, and `python3` (override with `PYTHON=`)
for the checks that every page is valid UTF-8. It copies `theme/` into
`www/theme/`, runs each generator into its path, stamps the `?v=` cache tag,
and then runs six checks — any of which fails the build:

- URLs built at runtime in theme JS carry a base
- the three frozen engine URLs still exist
- every section carries the site bar
- every `/theme/…` asset a page references is actually present
- no sub-site link escapes its base (see below)
- the search indexes carry their base

The generated output under `www/spec`, `www/faq`, `www/book`, `www/modules`
and `learn/` **is committed**, so the
repository is publishable as-is and the Pages workflow needs no build step.
Run `./build.sh` and commit the result whenever a source changes.

### The learning sections

On 23 October 2026 the tour, the drills, the cookbook, Raku by example and Raku
Behind the Docs moved to [learn.raku.online](https://learn.raku.online/), a
RakuPress site for learners. They are still written and built here, the same
way as before, but into `learn/` instead of `www/`, and GitHub Pages does not
publish `learn/`. The learning site's build reads `learn/` and `www/theme/`
from this repository, puts its own site bar in place of `theme/shell.js`, and
points every link that leaves the moved sections back at raku.online.

Nothing that pointed at the old addresses breaks:

- every page of a moved section leaves a page at its old address in `www/`,
  written by `build_redirects`: a meta refresh, a script that keeps the
  `#fragment`, and the canonical address for crawlers. Like the `/ecosystem/`
  stubs, they carry no site bar and stay out of the sitemap;
- `relink_learn` rewrites raku.online's own links to the moved sections to
  their new addresses after every build, so readers here never go through a
  redirect;
- the site bar's Learn menu links to learn.raku.online.

`raku.js`, `rakujs.js` and `rakujs.wasm` stay here, at their frozen
addresses: the moved pages load them from https://raku.online/.

### Looking at it locally

```sh
rakupp ~/raku++/showcase/rakus/rakus.raku 8973 www
```

`rakus` is the static server from the rakupp repo — a Raku program run by
`rakupp`. Any static server does, as long as it sends `.wasm` as
`application/wasm` (otherwise Emscripten falls back to a slow non-streaming
compile); `file://` will not work at all, because it cannot load a Worker.

`sites/spec/verify.sh` is a separate, slower gate: it runs every documented
example against `rakupp`, against Rakudo as an oracle, and against the
WebAssembly build, so a wrong output cannot go live. It does not publish.

### Why the sub-sites have a base

The tour and the spec used to be their own domains and emitted root-absolute
links (`/loops/`, `/methods/junctions/`). On one origin they collide — both had
a `/regexes` and a `/variables` — so each is mounted under a prefix and their
generators take it from their own `src/site.raku`:

```raku
base       => '/tour',      # or '/spec'
theme-out  => False,        # the root build places the shared theme
theme-dir  => '../../theme',
```

Everything that emits a URL runs through it: page templates, links written in
Markdown sources, and the URLs baked into `search-index.json`. The theme's own
JavaScript reads `window.__SITE_BASE`, which the page shell publishes, so the
dashboard and search fetch their data from the right place.

## Deploy

GitHub Pages, from `main`. `.github/workflows/pages.yml` uploads `www/`
verbatim — there is no build step in CI, which is why the generated output is
committed.

```sh
./build.sh
git add -A && git commit -m "…"
git push origin main
```

That's the whole deployment. There is no other path; an earlier `deploy.sh`
mirrored `www/` to a server over sshfs, and both the mount and the script are
gone.

### If you ever self-host

Pages already sends `access-control-allow-origin: *` and serves `.wasm` as
`application/wasm`. Anywhere else needs both, or cross-origin embeds fail to
load the interpreter and streaming compilation is lost. For nginx:

```nginx
location ~* \.(wasm|js)$ {
    add_header Access-Control-Allow-Origin *;
}
```

plus `application/wasm wasm;` in `mime.types`.

## The frozen URLs

Three files can never move:

```
https://raku.online/raku.js        loaded by other people's pages
https://raku.online/rakujs.js      raku.js resolves it relative to itself
https://raku.online/rakujs.wasm    located via locateFile, same base
```

`build.sh` asserts all three exist on every run. Related: `raku.js` builds its
"open in playground" button as the site root plus `#code=…` — for a copy served
from anywhere else that root is `https://raku.online/`, and for one served from
here (or a `localhost` mirror) it is the base the script itself came from, so
embeds already published elsewhere link to `/` expecting the playground.
`www/index.html` forwards anything carrying `#code=`, `#stdin=`, `?url=` or
`?file=` to `/play/` with the query and fragment intact. That forward is
permanent — copies of the old script will be cached in browsers and sitting on
other people's servers for a long time.

## Shareable links

The playground opens pre-filled from URL parameters — nothing is stored
server-side:

| URL form | Where the code lives |
|---|---|
| `#code=<data>` | in the URL itself (deflate-compressed, base64url) |
| `?gist=<id>[&file=<name>]` | a GitHub gist, fetched client-side |
| `?gh=<owner>/<repo>/<branch>/<path>` | a file in a GitHub repo (raw) |
| `?url=<encoded-url>` | any https URL whose host allows CORS fetches |

Append `&run=1` to run the code on load, `&live=1` to switch Live mode on, and
`&docs=1` the [Docs](#docs) links. The **🔗 Share** button builds the
`#code=` form and copies it; the **📂 Open…** button accepts a pasted GitHub /
gist / raw URL and rewrites the address bar to the matching persistent link.

A collapsible **Stdin** strip under the editor feeds the program's standard
input (`get`, `lines`, `prompt`, `$*IN` — EOF after the last line, fresh per
run). Non-empty input travels with share links as `&stdin=<data>`, encoded the
same way as `#code=`.

Example:

```
https://raku.online/play/?gh=ash/rakupp/main/examples/anagrams.raku&run=1
```

## Embedding on other pages (`raku.js`)

`www/raku.js` turns the playground into a widget any site can drop in. One
script tag, then any element with `data-raku` becomes a runnable editor:

```html
<script src="https://raku.online/raku.js"></script>

<!-- shows the code, and makes it runnable -->
<pre data-raku>say "Hello from an embedded editor!";</pre>

<!-- an empty editor to type into -->
<div data-raku data-rows="6"></div>
```

Per-element attributes: `data-run` (run once on load), `data-stdin="…"` (preset
standard input and reveal the input box), `data-rows="N"` (initial height),
`data-theme="light|dark"` (force a theme; default follows the OS),
`data-hide="…"` (leave parts of the chrome out — below), `data-playground="…"`
(where this block's ↗ button goes, or `false` for no button).

Script-tag options: `data-theme="…"` (page-wide theme default), `data-selector`
(what to enhance, default `[data-raku]`), `data-hide="…"` and
`data-playground="…"` (the same two, as a default for every block on the page),
and `data-auto` — with it, ordinary highlighter code blocks
(`<pre><code class="language-raku">`, what markdown / Prism / highlight.js emit)
become runnable with no `data-raku`, so authors add the script once and change
nothing else:

```html
<script src="https://raku.online/raku.js" data-auto></script>
```

`data-auto` matches `language-raku` on the `<code>` (highlighters) **or** a
bare `raku`/`language-raku` class on the `<pre>` itself.

### Showing less of the widget

Every part of the chrome is on by default; `data-hide` names the ones to leave
out, on a block or on the script tag for the whole page:

```html
<pre data-raku data-hide="playground exit">say "quietly";</pre>
```

| Part | What goes |
|---|---|
| `run` | the ▶ Run button (pair with `data-run`, or the block only shows code) |
| `status` | the bar's status line — `running…`, then `exit 0 · 5 ms` |
| `copy-code` | the Copy button in the bar |
| `copy-output` | the Copy button on the output pane |
| `playground` | the ↗ button that hands the program to the playground |
| `exit` | the `— exit 0 · 5 ms —` footer, and the same report in the bar |
| `stdin` | the input box — a `data-stdin` preset is still fed to the program |
| `bar` | the whole top strip: `run status copy-code playground` |
| `copy` | both Copy buttons |

A block's list is read on top of the page's, and a `-` prefix takes a part back:
`data-hide="playground"` on the script tag with `data-hide="-playground"` on the
one block that should still offer it. The ↗ button has a second off switch,
since it is the one people reach for first — `data-playground="false"`, or
`off` / `no` / `none` / an empty value. Nothing here changes the default: a
widget with no new attributes looks exactly as it always has.

The one thing a host page can restyle is the accent — the ▶ Run fill, the ■ Stop
outline, and error text. `:host { all: initial }` isolates everything else, but
custom properties inherit through a shadow boundary, so the widget takes its
accent from one:

```css
:root { --rk-embed-accent: #0969da; }   /* or on a wrapper, for one editor */
```

course.raku.org uses exactly this to tint the editors its own blue.

Attach programmatically with `RakuEmbed.enhance(el, opts)` / `RakuEmbed.enhanceAll()`.

The guide is at **[/embed/](https://raku.online/embed/)**; the
**[builder](https://raku.online/builder/)** lets you paste code, tick options
and copy a ready snippet with a live preview; **[/demo/](https://raku.online/demo/)**
shows every pattern side by side.

Nobody has to load it from here. `raku.js` resolves `rakujs.js` and
`rakujs.wasm` relative to its own URL, so the three files copied into one
directory of any site are a complete offline install — that is what
[/embed/#host-it-yourself](https://raku.online/embed/#host-it-yourself)
documents, and what the engine half of `rakujs-<tag>.zip` on each
[rakupp release](https://github.com/ash/rakupp/releases) is for. The only thing
that changes for a self-hoster is the ↗ button: with no playground behind their
copy it opens raku.online, and `data-playground="…"` on the script tag sends it
somewhere else — or removes it, with `false`.

Design points that make it embed-safe:

- **Each editor is in its own Shadow DOM** — the host page's CSS can't reach in
  and the widget's styles can't leak out, so it looks identical on any site.
- **All blocks on a page share one Web Worker / one WASM instance** (built from
  a Blob so it works cross-origin), so ten code blocks still download the
  interpreter once. Programs run one at a time.
- The **input box appears only when the code reads stdin** (`get`/`lines`/
  `prompt`/`$*IN`); the **output box appears on the first run**.

### WordPress block editor

Gutenberg rejects a bare boolean attribute, so `<pre data-raku>` in a Custom
HTML block fails validation — write `data-raku=""` (explicit empty value) and
it passes. Better, skip Custom HTML entirely:

1. Load `raku.js` **with `data-auto`** once (theme/footer, gated by category).
2. Use the normal **Code block**, and in its **Advanced → Additional CSS
   class(es)** field add `raku`.

That Code block becomes a runnable editor — native editor UI, only the blocks
you tag, no plugin, no Custom HTML.

**Note:** post content often strips `<script>`, so add the one script line to
the theme/footer (or via a plugin) and use `<pre data-raku>` blocks in posts —
those are plain content and survive sanitizing.

## Cache tags

Nothing is served without a `?v=` tag, and `build.sh` stamps all of them from
content hashes, so a stale asset is not a thing a reader can get:

| tag | covers | stamped into |
|---|---|---|
| engine | `rakujs.{js,wasm}`, `play/examples.js`, `play/worker.js` | `play/index.html`, and `raku.js` for its own imports |
| theme | everything in `theme/` | every page on the site |
| raku.js | `raku.js` itself | every page that embeds an editor |
| drills | the drills' own JS, CSS and data | `drills/index.html` |

The site bar names the engine, and takes that name from the engine itself at
runtime — `raku.js` and the drills' loader both publish `window.__RAKUPP_VERSION`
and a `rakupp:ready` event when the interpreter reports in. It is deliberately
not stamped at build time: the version that matters is the one compiled into
`www/rakujs.wasm`, which is not recoverable from the artifact and drifts from
whatever `rakupp` is on `PATH`. Until an engine loads, and on pages that load
none, the chip just reads `Raku++`.

The theme tag is one value for the whole site on purpose. The generators used to
stamp `/theme/` references with their own per-site version, so the identical
`shell.js` was fetched twice under two URLs — which defeats the point of one
origin. Stamping is idempotent: running `./build.sh` twice produces no diff.

The bare `https://raku.online/raku.js` other people embed carries no tag, and
must not — that URL is frozen. It gets its freshness from its own `?v=` on the
engine files it imports.

## Updating the interpreter

Build fresh artifacts in rakupp (`rakujs/build.sh`), copy `rakujs.{js,wasm}`
into `www/` and `examples.js` into `www/play/`, then:

```sh
./build.sh          # re-stamps ?v= so every cached copy refetches
git add -A && git commit -m "Engine vX.Y.Z" && git push origin main
```

The `?v=` tag is hashed over `rakujs.wasm`, `rakujs.js`, `play/examples.js` and
`play/worker.js`, and `raku.js` passes it to the engine it imports — so embeds
on other people's sites pick up the new build too.
