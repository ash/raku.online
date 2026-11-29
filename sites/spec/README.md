# spec — the Raku++ specification sites

Three sites, one source tree, one deploy. All are served from
**[raku.online/spec](https://raku.online/spec/)** (GitHub Pages),
and in the first two every example runs live in your browser via the same
WebAssembly build of [Raku++](https://github.com/ash/rakupp) that powers the
[raku.online](https://raku.online/) playground.

| Site | URL | What it is |
|---|---|---|
| **Spec** | `/` | The readable feature guide — one page per feature, prose plus runnable examples. 129 pages. |
| **Rules** | `/rules/` | The exhaustive reference: every operator filed by precedence level, and every type with its hierarchy, signatures and return types. 536 pages. |
| **Cases** | `/cases/` | Rules found by fixing: one sentence per rule, taken from the header of the regression test that holds it, under the test's name and what Rakudo said about it. 4,022 rules in 22 areas. See [Cases](#cases). |

Where [Roast](https://github.com/Raku/roast) is a conformance *test suite* and
[docs.raku.org](https://docs.raku.org/) documents the *library*, these sites pin
down last-mile behaviour: what a construct does, what it returns, and where this
implementation and Rakudo part company.

## The toolchain is Raku++ itself

Every generator here is written in Raku and run by `rakupp`; the sites are
previewed with `rakus`, the Raku++ static file server. Building the spec is
itself an act of dogfooding the interpreter it documents.

---

## Where the facts come from

Nothing on either site is retyped from somewhere else. Three sources, each
answering a different question — and one source deliberately *not* used.

**The official documentation** (a local `Raku/doc` checkout) is the authority on
what the language contains.

* `doc/Language/operators.rakudoc` carries the precedence ladder as a table — 26
  levels, tightest to loosest, each with its associativity — *and* is organised
  by that ladder: every operator is documented under a `=head1 <Level>
  precedence` section. So an operator's precedence comes from the document's own
  structure rather than from anyone's inference.
* `doc/Type/*.rakudoc` gives each type its `=TITLE`/`=SUBTITLE`, its declaration
  line (`class Int is Cool does Real { }` — the hierarchy), and for every routine
  a `=head2` heading, an indented block of signatures including `-->` return
  types, and a prose statement of what it does.
* Both carry examples annotated with the output they are *expected* to produce:
  `say 1 + 1; # OUTPUT: «2␤»`.

**Raku++ itself**, probed. Each construct is fed to the interpreter in a minimal
use and classified by whether it *parses*. A type error still proves the spelling
is known; only a parse error does not. That is what the "Raku++ parses this" chip
and the `gap` badge mean — measured, never asserted.

**Rakudo**, as an oracle. Not read — *run*. Every example is executed by it, and
its answer is treated as what the language actually does.

### What is not read: Rakudo's grammar

An earlier version of `tools/inventory.raku` parsed
`rakudo/src/Perl6/Grammar.nqp`. It was seductive — the grammar has exact
precedence letters (`y=` … `b=`) and internal flags (`iffy`, `thunky`, `fiddly`)
that no documentation mentions, and it declares constructs the docs never
describe.

That is precisely the problem. Those are facts about one implementation's
parser, not about Raku, and publishing them would quietly turn this into a
description of Rakudo's internals — a wrong path to be led down while believing
you are documenting a language.

The cost is visible and accepted: the operator inventory went from 292
constructs to 181 when the grammar was dropped. The remaining 181 are the ones
the language documents.

---

## Verification

A rule ships only when its declared output is what **both** engines produce.

```sh
rakupp rules.raku --verify                  # every example on rakupp
rakupp rules.raku --verify --oracle=rakudo    # …and on Rakudo, which must agree
```

`build.raku` adds a third gate — running every example through the node-target
build of `raku.js` under Bun — so a browser-only divergence also fails the build.
`./verify.sh` runs all of them and aborts on any drift.

Where the two engines genuinely differ, the page says so in a static block
showing both, rather than claiming either is the language.

---

## The generated artefacts

Run in this order; each writes a committed data file under `src/data/`, so a
site build needs neither a Rakudo checkout nor the doc sources.

| Tool | Reads | Writes | Purpose |
|---|---|---|---|
| `tools/inventory.raku` | doc `operators.rakudoc`, rakupp probe | `inventory.raku` | every documented operator, its precedence level, whether Raku++ parses it |
| `tools/matrix.raku` | inventory, both engines | `matrix.raku` | the behaviour matrix — each operator against a battery of operand types |
| `tools/divergences.raku` | matrix | `DIVERGENCES.md` | operator disagreements, grouped by root cause |
| `tools/typedoc.raku` | doc `Type/*.rakudoc`, `type-graph.txt` | `typedoc.raku` | 355 types, 2009 routines, their signatures and examples |
| `tools/typerun.raku` | typedoc, both engines | `typerun.raku` | every documented example, run three ways |
| `tools/conformance.raku` | typerun | `CONFORMANCE.md` | the Raku++ work list |
| `tools/snapshot.raku` | typerun, matrix, inventory | `history.jsonl` | appends one record per run, so the trend survives regeneration |

```sh
rakupp tools/inventory.raku --doc=/path/to/doc --rakupp=/path/to/rakupp
rakupp tools/matrix.raku    --rakupp=/path/to/rakupp --oracle=rakudo
rakupp tools/typedoc.raku   --doc=/path/to/doc
rakupp tools/typerun.raku   --rakupp=/path/to/rakupp --oracle=rakudo
rakupp tools/snapshot.raku  --rakupp=/path/to/rakupp --oracle=rakudo
```

Note that the run is not perfectly deterministic: two consecutive runs over
identical data have differed by roughly 1-2% of examples, because some
documentation examples print members of unordered collections or report timings.
A movement of a handful of examples between snapshots is noise; only tens of
examples are signal.

Run `snapshot.raku` last, after any regeneration. It appends one self-contained
JSON object to `src/data/history.jsonl` — aggregate verdict counts, matrix
totals, operator counts, both engine versions, and per-type counts — and never
rewrites an earlier line. `/rules/divergences/` draws a static chart from it;
the file is plain JSON Lines, so an interactive timeline can read it directly
later without the data having to be reconstructed.

`typerun` executes arbitrary documentation examples, so it runs them in a
sandbox directory — some of them write files — under a fork-and-alarm guard,
because a few block on input.

### The three-way comparison, and why it matters

Each documentation example carries the output the docs *assert*. Running it
gives two more answers, and the information is in how the three relate:

| Verdict | Meaning |
|---|---|
| `ok` | documentation, Rakudo and Raku++ all agree |
| `rakupp-differs` | doc and Rakudo agree — **Raku++ is wrong** |
| `doc-drift` | both engines agree — **the documentation is stale** |
| `rakudo-differs` | doc and Raku++ agree, Rakudo does not — usually a stale doc that **Raku++ was implemented from**, inheriting its error |
| `all-differ` | three answers; needs a human |
| `not-runnable` | neither engine runs it standalone |

The last two classes are why this is not a two-way comparison — and
`rakudo-differs` is the one where **no source can be trusted by default**. It can
mean a stale doc that Raku++ was implemented from, or a Rakudo bug the
documentation predates, and the two look identical from the outside.

The `asinh` case shows why that matters. The documentation and Raku++ both give
`1.asinh` as `0.881373587019543`; Rakudo gives `0.8813735870195429`. Working it
out: asinh(1) is ln(1+√2) = 0.88137358701954302523…, whose correctly-rounded
double has `0.881373587019543` as its shortest round-tripping representation. So
**Raku++ is right and Rakudo is one ulp low** — resolving this by "follow Rakudo"
would have made Raku++ less accurate.

Such cases are therefore examined one at a time and the finding recorded in
`src/rules/adjudications.raku`, keyed by type and the example's first line. The
site prints the ruling and its reasoning on the example itself; anything not yet
examined is shown as such rather than silently resolved.

### The trajectory so far

The comparison exists to be acted on, so the interesting figure is how `ok`
moves. Every column is the same corpus measured by the same tools; the current
numbers are always in [CONFORMANCE.md](CONFORMANCE.md).

| Verdict | 2026-07-25 (v1.1.0) | 2026-07-27 (v1.2.0) | 2026-07-29 (v1.5.0) | 2026-07-31 (v1.5.2) |
|---|---:|---:|---:|---:|
| `ok` — all three agree | 596 | 853 | 943 | **937** |
| `rakupp-differs` — Raku++ is wrong | 471 | 211 | 120 | **122** |
| `all-differ` — needs a human | 176 | 159 | 157 | 156 |
| `doc-drift` — the docs are stale | 104 | 119 | 123 | 124 |
| `not-runnable` | 88 | 88 | 88 | 88 |
| `rakudo-differs` — Rakudo is the odd one out | 16 | 21 | 20 | 24 |

Every column is a line in `src/data/history.jsonl`, which is what the chart on
`/rules/divergences/` draws — the table and the chart cannot disagree. There were
two runs at v1.2.0 (596→835 and 835→853); the column above is the later one.

v1.5.0 → v1.5.2 is the first pair of columns that does not move: six examples
either way, against a run-to-run jitter of 15–30. Read it as *unchanged*, not as
a small regression. Roast went the other way over the same span — 196395 to
196568 assertions — which is the more sensitive measure at this point, because
the documentation corpus has largely been exhausted as a source of new failures.

Two cautions when reading a delta. `rakupp-differs` is not a clean progress
metric on its own: fixing Raku++ reshuffles rows between `all-differ`,
`doc-drift` and `rakupp-differs` as the three answers realign — track `ok`. And
the count carries a few points of run-to-run jitter, because Rakudo randomises
hash iteration order per process, so every example whose output gists a Hash or
a QuantHash flips between `ok` and `rakudo-differs` between runs. A move of ±5
with a flat Roast gate is noise.

---

## Cases

The Spec is written from features and the Rules from the documentation. Cases
come from the other end, from what broke: every regression test in rakupp
(`t/regression/*.raku`, `t/siblings/families/*.txt`) opens with a comment that
says what was wrong and what is right, and each rule those comments state is
one line of `src/data/cases.tsv`.

That file is not written here. It comes from rakupp's
`docs/dev/findings/rule-ledger-pilot-2026-11-29`: its `tools/merge.py` joins the
extracted sentences to the commit that added each test and to what Raku++ and
Rakudo each said when the test was run, and writes `cases.tsv` there. Copy it over to refresh:

```sh
cp ../../../rakupp/docs/dev/findings/rule-ledger-pilot-2026-11-29/cases.tsv src/data/
rakupp cases.raku
```

Three things to know before changing it:

* **The sentences are extracted, not written.** A language model read the test
  headers under a brief (in that directory) and nobody has reviewed the result
  one by one. The site says so on every page; keep it saying so until that
  changes.
* **A verdict belongs to a test, not a rule.** It records whether the whole
  test file passes, so `cases.raku` prints it on the test's heading and never
  on a rule. A rule-level badge would claim a check nobody made.
* **A heading names both engines.** "Passes on Rakudo" alone says nothing about
  Raku++. Each regression test shows what Raku++ did and what Rakudo did; a
  sibling family shows on how many of its probes Raku++ gives Rakudo's answer
  (from rakupp's `t/siblings/known.txt`). `engine` and `oracle` in
  `src/cases/site.raku` name the two builds the data was taken under.
* **`cases.raku` runs nothing.** There is no `--verify`: a rule has no runnable
  example of its own yet. The example under a rule is prose from the header.

A rule's address is the test's name and the rule's number in that header —
`/cases/syntax/#term-or-operator.2` — so it survives a re-extraction as long as
the header keeps its order.

## Layout

```
build.raku            the Spec generator            -> out/
rules.raku            the Rules generator           -> out/rules/
cases.raku            the Cases generator           -> out/cases/
verify.sh             build all three + the checks (pre-push gate)
tools/                the extractors above
src/
  site.raku           Spec config
  theme/              base.css, rules.css, spec.js, rules.js, search.js
  pages/<cat>/*.md    Spec pages
  rules/
    site.raku         Rules config: topics, and the precedence ladder
    adjudications.raku  hand-written rulings on disagreements
    pages/<topic>/*.md  hand-written rule pages
  cases/
    site.raku         Cases config: the areas
  data/*.raku         generated, committed — the site build reads only these
  data/cases.tsv      the cases, written in rakupp (see Cases)
out/                  generated site (git-ignored)
```

## Authoring

### A Spec page

```
---
title: Integer literals
status: full            # full | partial | divergent | ni
order: 10
summary: One-line teaser shown in nav cards and the page header.
---
```

### A Rules page

Naming the construct pulls in its precedence, associativity and section
automatically — an author never restates a machine fact.

```
---
title: Concatenation
sym: "~"
cat: infix
status: written
summary: One line shown in the nav and under the title.
---
```

Then `## Rules`, `## Traps` and `## Errors`; each `###` inside them becomes a
numbered, anchored, citable rule — `R1`, `T2`, `E1`.

Any construct with no hand-written page still gets one, pre-filled with what was
extracted and badged **Skeleton**, and `/rules/coverage/` counts written against
total — so a missing rule is visible rather than absent.

### Fences

` ```raku ` is a runnable editor; follow it with ` ```output ` to declare the
expected output, which `--verify` then enforces. Options: `run` (auto-run),
`stdin="…"`, `rows="8"`. Also `syntax` and `text` for static blocks, and `bad`
for code that is meant to fail — shown, never run, never verified.

## Build & preview

```sh
rakupp build.raku                  # the Spec  -> out/
rakupp rules.raku                  # the Rules -> out/rules/
rakupp cases.raku                  # the Cases -> out/cases/
rakupp path/to/rakus.raku 8080 out # preview at http://127.0.0.1:8080/
```

## Publishing

The sites publish as part of **raku.online**, at `/spec/`, `/spec/rules/` and `/spec/cases/`.
Build them into the site tree and commit the result:

```sh
../../build.sh spec        # build.raku --clean, rules.raku, cases.raku, then -> www/spec
```

then commit `www/` **together with** these sources, and push. The repo's
`.github/workflows/pages.yml` serves `www/` **verbatim** — it runs no build step
at all, so committing the sources alone changes nothing a visitor sees.

This is not how it used to work. The spec was its own repo on its own domain,
with a `pages.yml` that installed the latest released `rakupp` and built the site
in CI; before that, a `deploy.sh` mirrored `out/` over sshfs. Both are gone, and
so is the domain. Notes elsewhere describing either are describing history.

**Nothing verifies on publish** — Pages only copies. So verification is a
local pre-push gate:

```sh
./verify.sh          # build both sites, run all three checks, publish nothing
```

It reads `RAKUPP`, `ORACLE` and `WASM` from a git-ignored `.verify.env` (or the
older `.deploy.env`) and fails on any example drift. Run it before pushing.

The engine is **not** copied here — pages load `https://raku.online/raku.js`,
reusing the interpreter and cache of the
[raku.online](https://github.com/ash/raku.online) playground.
