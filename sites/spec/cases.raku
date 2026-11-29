#!/usr/bin/env raku
# cases.raku — static generator for Raku Cases, published as a sub-site at
# /cases/ alongside the spec and the Rules.
#
#   rakupp cases.raku                      # build src/data/cases.tsv -> out/cases
#
# What makes this different from build.raku and rules.raku:
#
#   * The Spec is written from features and the Rules from the documentation.
#     Cases come from the other end: from what broke. Every regression test in
#     rakupp opens with a comment saying what was wrong and what is right, and
#     each of those comments holds one or more rules of the language. A case is
#     one such rule, in one sentence, with the test that holds it.
#
#   * Nothing here is written by hand, and nothing is run. The sentences were
#     extracted from the test headers (rakupp's
#     docs/dev/findings/rule-ledger-pilot-2026-11-29, whose tools/merge.py
#     writes src/data/cases.tsv), and what Rakudo says about each test was
#     recorded there too. A build reads that one file.
#
#   * A verdict belongs to a TEST, not to a rule: it says whether the whole file
#     passes. So it is printed once, on the test's heading, and never on a rule
#     — a rule-level badge would claim a check nobody made.
#
#   * A heading names BOTH engines. "Passes on Rakudo" alone says nothing about
#     Raku++, and for a sibling family it hid that Raku++ differs from Rakudo on
#     some of the probes. So every heading says what each engine did.
#
# Must run after build.raku, which owns out/ and clears it with --clean.

my %SITE;
my $VERSION = '';

my $THEME-SCRIPT = q:to/JS/;
(function () {
  var KEY = 'raku-theme';
  var mql = window.matchMedia('(prefers-color-scheme: dark)');
  var ICON = { system: '◐', light: '☀', dark: '☾' };
  function stored() { try { return localStorage.getItem(KEY) || 'system'; } catch (e) { return 'system'; } }
  function effective(s) { return (s === 'dark' || (s === 'system' && mql.matches)) ? 'dark' : 'light'; }
  function apply(s) {
    var d = document.documentElement;
    d.setAttribute('data-theme', s);
    d.setAttribute('data-theme-active', effective(s));
    var btn = document.querySelector('.theme-btn');
    if (btn) btn.textContent = ICON[s] || ICON.system;
    document.querySelectorAll('.theme-menu [data-theme-set]').forEach(function (el) {
      el.setAttribute('aria-checked', el.getAttribute('data-theme-set') === s ? 'true' : 'false');
    });
  }
  apply(stored());
  mql.addEventListener('change', function () { if (stored() === 'system') apply('system'); });
  window.__setTheme = function (s) { try { localStorage.setItem(KEY, s); } catch (e) {} apply(s); };
  document.addEventListener('DOMContentLoaded', function () {
    apply(stored());
    var sw = document.querySelector('.theme-switch');
    if (!sw) return;
    var btn = sw.querySelector('.theme-btn'), menu = sw.querySelector('.theme-menu');
    function open(o) { menu.hidden = !o; btn.setAttribute('aria-expanded', o ? 'true' : 'false'); }
    btn.addEventListener('click', function (e) { e.stopPropagation(); open(menu.hidden); });
    menu.addEventListener('click', function (e) {
      var b = e.target.closest('[data-theme-set]');
      if (b) { window.__setTheme(b.getAttribute('data-theme-set')); open(false); btn.focus(); }
    });
    document.addEventListener('click', function (e) { if (!sw.contains(e.target)) open(false); });
    document.addEventListener('keydown', function (e) { if (e.key === 'Escape' && !menu.hidden) { e.stopPropagation(); open(false); btn.focus(); } });
  });
})();
JS

# ---------------------------------------------------------------------------
# Text helpers
# ---------------------------------------------------------------------------

sub esc(Str $s --> Str) {
    $s.subst('&', '&amp;', :g).subst('<', '&lt;', :g).subst('>', '&gt;', :g)
}
sub esc-attr(Str $s --> Str) { esc($s).subst('"', '&quot;', :g) }

# A rule sentence marks code with backticks and uses no other markup. An odd
# number of backticks means one of them is itself code (a rule about the
# backtick), so the sentence is printed as it stands.
sub code-spans(Str $text --> Str) {
    my @seg = $text.split('`');
    return esc($text) if @seg.elems %% 2;
    my @out;
    for @seg.kv -> $idx, $s {
        @out.push($idx %% 2 ?? esc($s) !! '<code>' ~ esc($s) ~ '</code>');
    }
    @out.join
}

sub json-str(Str $s --> Str) {
    my $e = $s.subst('\\', '\\\\', :g).subst('"', '\\"', :g)
             .subst(/ \t /, ' ', :g).subst(/ \n /, ' ', :g);
    '"' ~ $e ~ '"'
}

sub thousands(Int $n --> Str) {
    my $s = $n.Str;
    my @parts;
    while $s.chars > 3 {
        @parts.unshift($s.substr($s.chars - 3));
        $s = $s.substr(0, $s.chars - 3);
    }
    @parts.unshift($s);
    @parts.join(',')
}

sub plural(Int $n, Str $one, Str $many = $one ~ 's' --> Str) {
    thousands($n) ~ ' ' ~ ($n == 1 ?? $one !! $many)
}

sub asset-version(--> Str) {
    my $blob = <cases.raku src/cases/site.raku src/data/cases.tsv>.map({ slurp($_) }).join;
    my $p = run('cksum', :in, :out);
    $p.in.print($blob);
    my $closed = $p.in.close;   # held, not sunk: a Proc sunk after a non-zero exit throws
    $p.out.slurp(:close).words[0].substr(0, 8)
}

# ---------------------------------------------------------------------------
# The data
# ---------------------------------------------------------------------------

class Case {
    has Str  $.id;        # test name, a dot, the rule's number in that test's header
    has Str  $.area;
    has Str  $.scope;     # language | divergence
    has Str  $.rakupp;    # of the TEST, under Raku++: pass | fail | timeout | family
    has Str  $.rakudo;    # of the TEST, under Rakudo: pass | fail | timeout | family
    has Str  $.cause;     # of a test that does not pass
    has Bool $.sure;      # False: the header did not state the rule plainly
    has Str  $.date;
    has Str  $.probe;     # path of the test in the rakupp repository
    has Int  $.nprobes;   # a sibling family's probe count
    has Int  $.agree;     # …and on how many of them Raku++ gives Rakudo's answer
    has Str  $.commit;
    has      @.refs;
    has      @.also;      # other tests whose header states the same rule
    has Str  $.rule;
    has Str  $.example;

    method test(--> Str)    { $!id.substr(0, $!id.rindex('.')) }
    method num(--> Str)     { $!id.substr($!id.rindex('.') + 1) }
    method family(--> Bool) { $!probe.starts-with('t/siblings') }
    method own(--> Bool)    { $!cause eq 'drives-rakupp' }
    # Confirmed: both engines run the test and both pass, or Raku++ gives
    # Rakudo's answer on every probe of the family.
    method confirmed(--> Bool) {
        self.family ?? $!agree == $!nprobes !! ($!rakupp eq 'pass' && $!rakudo eq 'pass')
    }
}

sub load-cases(Str $path --> Array) {
    my @lines = slurp($path).lines;
    my @head  = @lines.shift.split("\t");
    my @want  = <id area scope rakupp rakudo cause sure date probe nprobes agree commit refs also rule example>;
    die "$path: columns are {@head.join(' ')}, expected {@want.join(' ')}"
        unless @head.join(' ') eq @want.join(' ');
    my @out;
    for @lines.kv -> $ln, $line {
        next unless $line.chars;
        my @f = $line.split("\t");
        die "$path line {$ln + 2}: {@f.elems} fields, expected {@want.elems}"
            unless @f.elems == @want.elems;
        @out.push: Case.new(
            id => @f[0], area => @f[1], scope => @f[2], rakupp => @f[3], rakudo => @f[4], cause => @f[5],
            sure => (@f[6] eq '1'), date => @f[7], probe => @f[8], nprobes => @f[9].Int, agree => @f[10].Int,
            commit => @f[11], refs => @f[12].words.Array, also => @f[13].words.Array,
            rule => @f[14], example => @f[15]);
    }
    @out
}

# ---------------------------------------------------------------------------
# HTML assembly
# ---------------------------------------------------------------------------

sub base(--> Str) { %SITE<base> }

my %AREA-TITLE;       # slug -> title
my %HOME-OF;          # test name -> the area page that carries its section
my %AREAS-OF;         # test name -> { area => number of language rules }
my %DIVERGES;         # test name -> number of divergence records

sub area-url(Str $slug --> Str) { base() ~ '/' ~ $slug ~ '/' }

# What the engines said about a test: one chip an engine, each (label, css
# class, tooltip). A sibling family gets a single chip, because what it records
# is the comparison itself.
sub verdicts(Case $c) {
    my $o = %SITE<oracle>;
    my $e = %SITE<engine>;
    if $c.family {
        my $n = $c.nprobes;
        my $m = $c.agree;
        return (("Raku++ matches Rakudo on all $n probes", 'v-ok',
                 "A sibling family: $n small programs, each with the output Rakudo gives committed beside it. " ~
                 "$e gives the same output on every one."),)
            if $m == $n;
        return (("Raku++ matches Rakudo on $m of $n probes", 'v-part',
                 "A sibling family: $n small programs, each with the output Rakudo gives committed beside it. " ~
                 "$e gives the same output on $m; the other {$n - $m} are known divergences, and which rule they touch has not been looked at."),);
    }
    my @chips;
    if    $c.rakupp eq 'pass'    { @chips.push(('Raku++ passes', 'v-ok', "$e runs this test file and it passes.")) }
    elsif $c.rakupp eq 'timeout' { @chips.push(('Raku++ times out', 'v-diff', "$e did not finish this test file in 90 seconds.")) }
    elsif $c.rakupp eq 'skip'    { @chips.push(('Raku++ not run', 'v-skip', "The test needs a module that was not installed when it was run.")) }
    else                         { @chips.push(('Raku++ does not pass', 'v-diff', "$e runs this test file and it does not pass.")) }

    my %why =
        'assertions-fail'  => 'it runs, and some of its checks fail',
        'compile-refused'  => 'it is refused at compile time',
        'dies-at-run-time' => 'it dies at run time';
    if    $c.rakudo eq 'pass'    { @chips.push(('Rakudo passes', 'v-ok', "$o runs this test file as written and it passes.")) }
    elsif $c.rakudo eq 'timeout' { @chips.push(('Rakudo times out', 'v-diff', "$o did not finish this test file in 90 seconds.")) }
    elsif $c.own                 { @chips.push(('Rakudo cannot run it', 'v-skip',
                                       "The test drives Raku++ itself (a compile flag, a backend, its own executable), so Rakudo cannot run it.")) }
    else                         { @chips.push(('Rakudo does not pass', 'v-diff',
                                       "$o does not pass this test file: {%why{$c.cause} // 'it fails'}. Which rule that touches has not been looked at.")) }
    @chips
}

sub ref-html(Str $r --> Str) {
    # `#N` is an issue of the rakupp repository; anything else (`rakudo#N`) is
    # named, not linked. rakupp's issues number in the hundreds, so a larger
    # bare number is a Rakudo issue written short and is left as text too.
    if $r ~~ / ^ '#' (\d+) $ / && (~$0).Int < 1000 {
        return '<a href="' ~ %SITE<rakupp> ~ '/issues/' ~ (~$0) ~ '">' ~ esc($r) ~ '</a>';
    }
    esc($r)
}

# One test and its rules. @cases are the rules shown here; the heading says
# where the test's other rules are.
sub group-html(@cases, Str :$page-area = '', Bool :$show-area = False --> Str) {
    my $c    = @cases[0];
    my $test = $c.test;
    my $chips = verdicts($c).map(-> ($label, $cls, $tip) {
        '<span class="case-verdict ' ~ $cls ~ '" title="' ~ esc-attr($tip) ~ '">' ~ esc($label) ~ '</span>'
    }).join;
    my @meta;
    @meta.push(esc($c.date));
    @meta.push('<a href="' ~ %SITE<rakupp> ~ '/commit/' ~ esc-attr($c.commit) ~ '">' ~ esc($c.commit) ~ '</a>');
    my @refs = @cases.map({ |.refs }).unique.sort;
    @meta.push(ref-html($_)) for @refs;

    my @else;
    for %(%AREAS-OF{$test} // %()).keys.sort -> $a {
        next if $a eq $page-area;
        @else.push('<a href="' ~ area-url($a) ~ '#' ~ esc-attr($test) ~ '">' ~
                   esc(%AREA-TITLE{$a}) ~ '</a> (' ~ %AREAS-OF{$test}{$a} ~ ')');
    }
    if !$show-area && (%DIVERGES{$test} // 0) {
        @else.push('<a href="' ~ base() ~ '/divergences/#' ~ esc-attr($test) ~ '">divergences</a> (' ~
                   %DIVERGES{$test} ~ ')');
    }

    my @parts =
        '<section class="case" id="' ~ esc-attr($test) ~ '" data-confirmed="' ~ ($c.confirmed ?? '1' !! '0') ~ '">' ~
        '<header class="case-head">' ~
        '<a class="case-name" href="' ~ %SITE<rakupp> ~ '/blob/main/' ~ esc-attr($c.probe) ~ '">' ~
            '<code>' ~ esc($test) ~ '</code></a>' ~
        '<span class="case-verdicts">' ~ $chips ~ '</span>' ~
        '<span class="case-meta">' ~ @meta.join(' · ') ~ '</span>' ~
        '</header><ol class="case-rules">';
    for @cases -> $r {
        my $tags = '';
        $tags ~= ' <a class="case-area" href="' ~ area-url($r.area) ~ '#' ~ esc-attr($test) ~ '">' ~
                 esc(%AREA-TITLE{$r.area}) ~ '</a>' if $show-area;
        $tags ~= ' <span class="case-inferred" title="The test\'s header did not state this plainly; ' ~
                 'the sentence was inferred from the test.">inferred</span>' unless $r.sure;
        my $ex = $r.example.chars
            ?? '<p class="case-ex">' ~ code-spans($r.example) ~ '</p>' !! '';
        my $same = '';
        if $r.also {
            my @links = $r.also.map(-> $t {
                %HOME-OF{$t}:exists
                    ?? '<a href="' ~ area-url(%HOME-OF{$t}) ~ '#' ~ esc-attr($t) ~ '"><code>' ~ esc($t) ~ '</code></a>'
                    !! '<code>' ~ esc($t) ~ '</code>'
            });
            $same = '<p class="case-also">Also held by ' ~ @links.join(', ') ~ '.</p>';
        }
        @parts.push(
            '<li id="' ~ esc-attr($r.id) ~ '">' ~
            '<a class="rule-id" href="#' ~ esc-attr($r.id) ~ '" title="' ~ esc-attr($r.id) ~ '">' ~ esc($r.num) ~ '</a>' ~
            '<div class="case-body"><p>' ~ code-spans($r.rule) ~ $tags ~ '</p>' ~ $ex ~ $same ~ '</div></li>');
    }
    @parts.push('</ol>');
    @parts.push('<p class="case-else">More from this test: ' ~ @else.join(', ') ~ '.</p>') if @else;
    @parts.push('</section>');
    @parts.join
}

# Rules -> tests, in the order the page shows them: sibling families first
# (they state a class of cases), then the regression tests by name.
sub by-test(@cases) {
    my %g;
    my @order;
    for @cases -> $c {
        my $t = $c.test;
        unless %g{$t}:exists {
            %g{$t} = [];
            @order.push($t);
        }
        %g{$t}.push($c);
    }
    my @fam  = @order.grep({ %g{$_}[0].family }).sort;
    my @rest = @order.grep({ !%g{$_}[0].family }).sort;
    (|@fam, |@rest).map({ %g{$_} }).Array
}

sub filter-html(Str $what --> Str) {
    '<div class="case-filter">' ~
    '<input type="search" id="case-q" placeholder="Filter ' ~ esc-attr($what) ~ '…" ' ~
        'aria-label="Filter ' ~ esc-attr($what) ~ '" autocomplete="off" spellcheck="false">' ~
    '<label><input type="checkbox" id="case-open"> only tests not confirmed on both engines</label>' ~
    '<span class="case-count" id="case-n" aria-live="polite"></span>' ~
    '</div>'
}

sub nav-html(%count, Str $current --> Str) {
    my @parts = '<nav class="sidebar"><div class="sidebar-head">' ~
        '<div class="brandbar"><span class="wordmark">Raku++</span>' ~
        '<span class="siteswitch">' ~
        '<a class="sw" href="' ~ %SITE<spec-base> ~ '/">spec</a>' ~
        '<a class="sw" href="' ~ %SITE<rules-base> ~ '/">rules</a>' ~
        '<a class="sw active" href="' ~ base() ~ '/">cases</a>' ~
        '</span></div>' ~
        '<div class="site-search"><input type="search" placeholder="Search the cases…" ' ~
        'aria-label="Search the cases" autocomplete="off" spellcheck="false">' ~
        '<span class="ss-hint" aria-hidden="true">/</span>' ~
        '<div class="ss-results" hidden></div></div></div><div class="sidebar-nav">';

    @parts.push(
        '<div class="nav-cat open">' ~
        '<button class="nav-cat-title" type="button" aria-expanded="true">' ~
        '<span class="nav-cat-chev" aria-hidden="true"></span>' ~
        '<span class="nav-cat-name">Areas</span>' ~
        '<span class="nav-count">' ~ %count.values.sum ~ '</span></button>' ~
        '<div class="nav-cat-body"><ul>');
    for @(%SITE<areas>) -> %a {
        next unless %count{ %a<slug> };
        my $active = ($current eq %a<slug>) ?? ' class="active"' !! '';
        @parts.push("<li><a$active href=\"{area-url(%a<slug>)}\">{esc(%a<title>)}" ~
                    "<span class=\"nav-count\">{%count{ %a<slug> }}</span></a></li>");
    }
    @parts.push('</ul></div></div>');

    my sub extra(Str $slug, Str $text) {
        my $active = ($current eq $slug) ?? ' class="active"' !! '';
        "<a$active href=\"{base()}/$slug/\">{$text}</a>"
    }
    @parts.push('<div class="nav-extra">' ~
        extra('reading', 'How to read a case') ~
        extra('divergences', 'Where Raku++ differs on purpose') ~
        extra('open', 'Not confirmed on both engines') ~
        '<a href="' ~ %SITE<rules-base> ~ '/">Raku Rules — every operator and type →</a>' ~
        '</div>');
    @parts.push('</div></nav>');
    @parts.join
}

sub page-shell(Str $title, Str $body, Str $nav, :$home = False --> Str) {
    my $repo       = esc-attr(%SITE<repo>);
    my $body-class = $home ?? 'home rules cases' !! 'rules cases';
    my $b = base();
    qq:to/HTML/
    <!doctype html>
    <html lang="en">
    <head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>{esc($title)}</title>
    <script>{$THEME-SCRIPT}</script>
    <link rel="stylesheet" href="/theme/base.css?v={$VERSION}">
    <!-- Cases is part of the spec, and laid out like the Rules: the spec layer
         gives the wordmark and the site switcher, the rules layer the sidebar,
         the tiles and the cards. cases.css adds only the rule lists. -->
    <link rel="stylesheet" href="/theme/spec.css?v={$VERSION}">
    <link rel="stylesheet" href="/theme/rules.css?v={$VERSION}">
    <link rel="stylesheet" href="/theme/cases.css?v={$VERSION}">
    <link rel="stylesheet" href="/theme/shell.css?v={$VERSION}">
    </head>
    <body class="$body-class">
    <button class="nav-toggle" aria-label="Menu">☰</button>
    <span class="theme-switch">
    <button class="theme-btn" aria-label="Theme" aria-haspopup="true" aria-expanded="false">◐</button>
    <ul class="theme-menu" hidden>
    <li><button data-theme-set="system"><span class="ti">◐</span> System</button></li>
    <li><button data-theme-set="light"><span class="ti">☀</span> Light</button></li>
    <li><button data-theme-set="dark"><span class="ti">☾</span> Dark</button></li>
    </ul>
    </span>
    $nav
    <main>
    <div class="content">
    $body
    </div>
    <footer>
    <span>Raku Cases — rules found by fixing, companion to the <a href="{%SITE<spec-base>}/">Raku++ Specification</a> and the <a href="{%SITE<rules-base>}/">Raku Rules</a>.</span>
    <span>The sentences were extracted from test headers on {%SITE<extracted>} and have not been reviewed one by one. <a href="$b/reading/">How to read a case</a>. <a href="$repo">Source</a>.</span>
    </footer>
    </main>
    <script src="/theme/shell.js?v={$VERSION}" defer></script>
    <script src="/theme/spec.js?v={$VERSION}" defer></script>
    <script>window.__SEARCH_INDEX = '{$b}/search-index.json';</script>
    <script src="/theme/cases.js?v={$VERSION}" defer></script>
    <script src="/theme/search.js?v={$VERSION}" defer></script>
    </body>
    </html>
    HTML
}

# ---------------------------------------------------------------------------
# Pages
# ---------------------------------------------------------------------------

sub crumbs(Str $here --> Str) {
    '<div class="crumbs"><a href="' ~ base() ~ '/">Raku Cases</a> › ' ~ esc($here) ~ '</div>'
}

sub render-area(%a, @cases --> Str) {
    my @groups = by-test(@cases);
    my $ok     = @groups.grep({ .[0].confirmed }).elems;
    crumbs(%a<title>) ~
    '<h1>' ~ esc(%a<title>) ~ '</h1>' ~
    '<p class="lede">' ~ code-spans(%a<blurb>) ~ '</p>' ~
    '<p class="case-sum">' ~ plural(@cases.elems, 'rule') ~ ' from ' ~ plural(@groups.elems, 'test') ~
        '. ' ~ thousands($ok) ~ ' of those tests are confirmed on both engines: Raku++ and ' ~ %SITE<oracle> ~
        ' both pass, or Raku++ gives Rakudo\'s answer on every probe of a family. The verdict is the ' ~
        'test\'s, not each rule\'s. <a href="' ~ base() ~ '/reading/">How to read a case</a>.</p>' ~
    filter-html('these rules') ~
    @groups.map({ group-html($_, page-area => %a<slug>) }).join
}

sub render-divergences(@cases --> Str) {
    my @groups = by-test(@cases);
    crumbs('Where Raku++ differs on purpose') ~
    '<h1>Where Raku++ differs on purpose</h1>' ~
    '<p class="lede">Places where a test\'s header says that Raku++ does something other than Rakudo ' ~
    'and means to, or that Rakudo is the one in the wrong.</p>' ~
    '<p class="case-sum">' ~ plural(@cases.elems, 'record') ~ ' from ' ~ plural(@groups.elems, 'test') ~
        '. Each sentence says what Raku++ does. These are not rules of the language: they are the ' ~
        'exceptions to "as Rakudo does", written down so that nobody mistakes them for bugs or for Raku.</p>' ~
    filter-html('these records') ~
    @groups.map({ group-html($_, :show-area) }).join
}

sub render-open(@cases --> Str) {
    my %first;       # test -> its first case
    my %n;           # test -> number of rules
    for @cases -> $c {
        %first{$c.test} //= $c;
        %n{$c.test}++;
    }
    my @tests  = %first.values.grep({ !.family });
    my @ours   = @tests.grep({ .rakupp ne 'pass' && .rakupp ne 'skip' }).sort({ .test });
    my @skip   = @tests.grep({ .rakupp eq 'skip' }).sort({ .test });
    my @differ = @tests.grep({ .rakupp eq 'pass' && (.rakudo eq 'fail' && !.own || .rakudo eq 'timeout') })
                       .sort({ .cause ~ ' ' ~ .test });
    my @own    = @tests.grep({ .rakupp eq 'pass' && .rakudo eq 'fail' && .own }).sort({ .test });
    my @fam    = %first.values.grep({ .family && .agree < .nprobes }).sort({ .test });
    my %why =
        'assertions-fail'  => 'runs; some checks fail',
        'compile-refused'  => 'refused at compile time',
        'dies-at-run-time' => 'dies at run time',
        'timeout'          => 'no result in 90 seconds';
    my %ours-why = 'fail' => 'does not pass', 'timeout' => 'no result in 90 seconds';

    my sub link(Case $c --> Str) {
        '<td><a href="' ~ area-url(%HOME-OF{$c.test}) ~ '#' ~ esc-attr($c.test) ~ '"><code>' ~
        esc($c.test) ~ '</code></a></td>'
    }
    my sub tail(Case $c --> Str) {
        '<td class="num">' ~ %n{$c.test} ~ '</td><td class="num">' ~ esc($c.date) ~ '</td></tr>'
    }
    my sub table(Str $middle-head, @rows --> Str) {
        '<table class="dv case-table"><thead><tr><th>Test</th>' ~ $middle-head ~
        '<th class="num">Rules</th><th class="num">Added</th></tr></thead><tbody>' ~ @rows.join ~ '</tbody></table>'
    }
    my sub count(@a --> Str) { ' <span class="case-h-n">' ~ @a.elems ~ '</span>' }

    my $ours-html = '';
    if @ours {
        $ours-html =
            '<h2 id="ours">Raku++ does not pass the test' ~ count(@ours) ~ '</h2>' ~
            '<p>These are in Raku++\'s own regression suite and did not pass when this page\'s data was ' ~
            'taken, on ' ~ esc(%SITE<engine>) ~ '.</p>' ~
            table('<th>What happened</th>',
                  @ours.map({ '<tr>' ~ link($_) ~ '<td>' ~ esc(%ours-why{.rakupp} // .rakupp) ~ '</td>' ~ tail($_) }));
    }

    crumbs('Not confirmed on both engines') ~
    '<h1>Not confirmed on both engines</h1>' ~
    '<p class="lede">The work list: every test on this site where Raku++ and ' ~ esc(%SITE<oracle>) ~
    ' do not both say yes.</p>' ~
    '<p>A rule here is unconfirmed, not wrong. Every test on this site is in Raku++\'s regression ' ~
    'suite, so Raku++ is expected to pass it; what is open is whether Rakudo agrees. A test fails on ' ~
    'Rakudo because Rakudo changed after the test was written, because the test needs something ' ~
    'Rakudo does not have installed, or because Raku++ holds a rule that Rakudo does not. Nobody has ' ~
    'sorted these yet, and a test may hold several rules of which one is in question.</p>' ~
    $ours-html ~
    '<h2 id="differs">Raku++ passes, Rakudo runs the test and does not' ~ count(@differ) ~ '</h2>' ~
    table('<th>What Rakudo did</th>',
          @differ.map({ '<tr>' ~ link($_) ~ '<td>' ~ esc(%why{.cause} // .cause) ~ '</td>' ~ tail($_) })) ~
    '<h2 id="families">Raku++ differs from Rakudo on some probes of a family' ~ count(@fam) ~ '</h2>' ~
    '<p>A sibling family is a set of small programs with Rakudo\'s output committed beside each. ' ~
    'Here Raku++ is the one that differs: the probes below are known divergences, kept on a list ' ~
    'that is only allowed to shrink. The family\'s rules still stand as what Rakudo does.</p>' ~
    table('<th class="num">Probes</th><th class="num">Raku++ differs on</th>',
          @fam.map({ '<tr>' ~ link($_) ~ '<td class="num">' ~ .nprobes ~ '</td><td class="num">' ~
                     (.nprobes - .agree) ~ '</td>' ~ tail($_) })) ~
    '<h2 id="own">Raku++ passes, Rakudo cannot run the test' ~ count(@own) ~ '</h2>' ~
    '<p>These tests drive Raku++ itself — a compile flag, another backend, its own executable — ' ~
    'while the rules their headers state are rules of the language. Each needs a probe that ' ~
    'Rakudo can run before its rules count as confirmed.</p>' ~
    table('', @own.map({ '<tr>' ~ link($_) ~ tail($_) })) ~
    (@skip
        ?? '<h2 id="skipped">Not run on Raku++: a module is missing' ~ count(@skip) ~ '</h2>' ~
           '<p>These tests need a module from the ecosystem that was not installed, or did not load, ' ~
           'when the data was taken. Raku++\'s own suite skips them in that case, and so does this page.</p>' ~
           table('', @skip.map({ '<tr>' ~ link($_) ~ tail($_) }))
        !! '')
}

sub render-reading(%stat --> Str) {
    my $o = %SITE<oracle>;
    my $r = %SITE<rakupp>;
    crumbs('How to read a case') ~
    qq:to/HTML/
    <h1>How to read a case</h1>
    <p class="lede">What a case is, where its sentence came from, and what the badges on a test do and do not say.</p>

    <h2 id="what">What a case is</h2>
    <p>A case is one rule of Raku, in one sentence, with the test that holds it. The
    <a href="{%SITE<spec-base>}/">Spec</a> is written from features and the
    <a href="{%SITE<rules-base>}/">Rules</a> from the documentation; the cases come from the other end,
    from what broke. Each one exists because a program once did the wrong thing on Raku++, someone
    found out what the right thing was, and a regression test was written so that it stays right.</p>
    <p>That makes this a record of where an implementation went wrong, which is where a language's
    rules are least obvious. It is not a complete description of Raku, and it leans toward the
    corners.</p>

    <h2 id="page">What is on a page</h2>
    <p>Rules are grouped by the test they came from. The heading of a group is the test's name,
    linked to the file in the <a href="$r">rakupp</a> repository; beside it are what Raku++ and
    Rakudo each did with the test, the date and the commit that added it, and any issue it cites. Under the heading
    are that test's rules in this area, numbered as they appear in the test's header.</p>
    <p>A rule's address is the test's name and its number: <code>term-or-operator.2</code> is the second
    rule of <code>t/regression/term-or-operator.raku</code>. Click a number to get a link to that rule.</p>

    <h2 id="sentences">Where the sentences come from</h2>
    <p>Every regression test in rakupp opens with a comment that says what was wrong and what is
    right. On {%SITE<extracted>} those comments were read, {thousands(%stat<tests>)} of them, and each
    rule they state was written out as one sentence. The reading was done by a language model
    working from a written brief; the brief, the scripts and the full ledger are in
    <a href="$r/tree/main/docs/dev/findings/rule-ledger-pilot-2026-11-29">rakupp's findings</a>.</p>
    <p>So a sentence here is a summary of what a test's author wrote, not a quotation and not a
    checked statement. Nobody has reviewed them one by one. Where the header did not state a rule
    plainly and the reader worked it out from the test itself, the rule is marked
    <span class="case-inferred">inferred</span>: {thousands(%stat<unsure>)} of the
    {thousands(%stat<rules>)} are. The example under a rule, when there is one, is taken from the
    header and was not run for this site either.</p>

    <h2 id="badge">What the badges say</h2>
    <p>A test's heading says what each engine did with the test file. Both engines ran every file
    once, as written: $o, and {%SITE<engine>}.</p>
    <table class="dv case-table"><thead><tr><th>Badge</th><th>Meaning</th><th class="num">Tests</th></tr></thead><tbody>
    <tr><td><span class="case-verdict v-ok">Raku++ passes</span></td><td>Raku++ runs the file and every check in it passes.</td><td class="num">{thousands(%stat<rakupp-pass>)}</td></tr>
    <tr><td><span class="case-verdict v-diff">Raku++ does not pass</span></td><td>Raku++ runs the file and it does not pass, or does not finish in 90 seconds.</td><td class="num">{thousands(%stat<rakupp-no>)}</td></tr>
    <tr><td><span class="case-verdict v-skip">Raku++ not run</span></td><td>The test needs an ecosystem module that was not installed, so neither the suite nor this site ran it.</td><td class="num">{thousands(%stat<rakupp-skip>)}</td></tr>
    <tr><td><span class="case-verdict v-ok">Rakudo passes</span></td><td>Rakudo runs the file and every check in it passes.</td><td class="num">{thousands(%stat<rakudo-pass>)}</td></tr>
    <tr><td><span class="case-verdict v-diff">Rakudo does not pass</span></td><td>Rakudo runs the file and it does not pass.</td><td class="num">{thousands(%stat<rakudo-fail>)}</td></tr>
    <tr><td><span class="case-verdict v-diff">Rakudo times out</span></td><td>No result from Rakudo in 90 seconds.</td><td class="num">{thousands(%stat<rakudo-timeout>)}</td></tr>
    <tr><td><span class="case-verdict v-skip">Rakudo cannot run it</span></td><td>The test drives Raku++ itself, so there is nothing for Rakudo to run.</td><td class="num">{thousands(%stat<own>)}</td></tr>
    <tr><td><span class="case-verdict v-ok">Raku++ matches Rakudo on all N probes</span></td><td>A sibling family: many small programs, each with Rakudo's output committed beside it, and Raku++ gives the same output on every one.</td><td class="num">{thousands(%stat<fam-full>)}</td></tr>
    <tr><td><span class="case-verdict v-part">Raku++ matches Rakudo on M of N probes</span></td><td>A sibling family where Raku++ still differs from Rakudo on some probes. The rules stand as what Rakudo does.</td><td class="num">{thousands(%stat<fam-part>)}</td></tr>
    </tbody></table>
    <p>A test is <em>confirmed on both engines</em> when both pass it, or when Raku++ matches Rakudo
    on every probe of a family: {thousands(%stat<confirmed>)} of the {thousands(%stat<tests>)} tests are.
    The rest are listed on <a href="{base()}/open/">Not confirmed on both engines</a>.</p>
    <p>The badges are on the test, not on a rule, because that is all that was measured. A passing
    test confirms a rule only if the test checks that rule, and a test that one engine does not pass
    may hold five rules of which one is in question. Giving each rule a probe of its own, with both
    engines' answers beside it, is the next step and has not been done.</p>

    <h2 id="missing">What is not here</h2>
    <ul>
    <li>Records about Raku++ alone — a crash, a leak, speed, a backend, the command line. The same
    reading produced {thousands(%SITE<engine-only> // 0)} of them; they are in the ledger and not on this site.</li>
    <li>Rules that Raku++ got right the first time. Nothing broke, so no test was written.</li>
    <li>Rules held only by <a href="https://github.com/Raku/roast">Roast</a>, the language's own test
    suite, which Raku++ runs as a gate.</li>
    <li>Duplicates under different wording have not been merged. Two tests that state one rule in
    the same words are joined ("Also held by"); two that word it differently appear twice.</li>
    </ul>
    HTML
}

sub render-home(%stat, %count --> Str) {
    my @cards;
    for @(%SITE<areas>) -> %a {
        next unless %count{ %a<slug> };
        @cards.push('<a class="topic-card" href="' ~ area-url(%a<slug>) ~ '">' ~
            '<b>' ~ esc(%a<title>) ~ '</b><span>' ~ code-spans(%a<blurb>) ~ '</span>' ~
            '<i>' ~ plural(%count{ %a<slug> }, 'rule') ~ '</i></a>');
    }
    '<h1>' ~ esc(%SITE<title>) ~ '</h1>' ~
    '<p class="lede">' ~ esc(%SITE<tagline>) ~ '</p>' ~
    '<p>The Spec explains features and the Rules file every operator and type. This is the third ' ~
    'view, from the other end: what went wrong on the way. Every regression test in Raku++ says ' ~
    'in its opening comment what the right behaviour is, and those comments, read together, are ' ~
    'a rulebook of the corners of the language — the places an implementation gets wrong first.</p>' ~
    '<p>The sentences were extracted from the tests on ' ~ esc(%SITE<extracted>) ~ ' and have not ' ~
    'been reviewed one by one. <a href="' ~ base() ~ '/reading/">How to read a case</a> says ' ~
    'what that means and what the badges on each test do and do not confirm.</p>' ~
    '<div class="cov-tiles">' ~
      '<div class="tile"><b>' ~ thousands(%stat<rules>) ~ '</b><span>rules</span></div>' ~
      '<div class="tile"><b>' ~ thousands(%stat<tests>) ~ '</b><span>tests they come from</span></div>' ~
      '<div class="tile"><b>' ~ thousands(%stat<confirmed>) ~ '</b><span>confirmed on both Raku++ and ' ~
          esc(%SITE<oracle>) ~ '</span></div>' ~
      '<div class="tile"><a href="' ~ base() ~ '/open/">' ~ thousands(%stat<tests> - %stat<confirmed>) ~
          ' are not →</a></div>' ~
      '<div class="tile"><a href="' ~ base() ~ '/divergences/">' ~ thousands(%stat<divergences>) ~
          ' divergences →</a></div>' ~
    '</div>' ~
    '<div class="topic-grid">' ~ @cards.join ~ '</div>'
}

sub write-page(Str $path, Str $html) {
    my $dir = $path.IO.dirname;
    mkdir $dir unless $dir.IO.d;
    spurt $path, $html;
}

# One record per rule, so a search for a construct lands on the rule itself.
sub search-index(@cases --> Str) {
    my @recs;
    for @cases -> $c {
        my $url = ($c.scope eq 'divergence' ?? base() ~ '/divergences/' !! area-url($c.area)) ~ '#' ~ $c.id;
        @recs.push('{"t":' ~ json-str($c.rule.subst('`', '', :g)) ~
                   ',"u":' ~ json-str($url) ~
                   ',"c":' ~ json-str(%AREA-TITLE{$c.area}) ~
                   ',"s":' ~ json-str('') ~
                   ',"b":' ~ json-str(($c.example.subst('`', '', :g) ~ ' ' ~ $c.test).trim) ~ '}');
    }
    '[' ~ @recs.join(",\n") ~ ']'
}

sub MAIN() {
    %SITE = EVAL slurp 'src/cases/site.raku';
    die "src/data/cases.tsv missing — it is written by rakupp's " ~
        "docs/dev/findings/rule-ledger-pilot-2026-11-29/tools/merge.py"
        unless 'src/data/cases.tsv'.IO.e;
    my @all = load-cases('src/data/cases.tsv');

    %AREA-TITLE{ .<slug> } = .<title> for @(%SITE<areas>);
    for @all -> $c {
        die "{$c.id}: area '{$c.area}' is not in src/cases/site.raku" unless %AREA-TITLE{$c.area}:exists;
    }

    my @rules = @all.grep({ .scope eq 'language' });
    my @div   = @all.grep({ .scope eq 'divergence' });

    my %by-area;
    for @rules -> $c {
        %by-area{$c.area} //= [];
        %by-area{$c.area}.push($c);
        %AREAS-OF{$c.test}{$c.area}++;
    }
    %DIVERGES{ .test }++ for @div;
    # A test's home is the first area, in menu order, that shows it.
    for @(%SITE<areas>) -> %a {
        for @(%by-area{ %a<slug> } // []) -> $c {
            %HOME-OF{$c.test} //= %a<slug>;
        }
    }
    my %count = %by-area.kv.map(-> $k, $v { $k => $v.elems });

    # One verdict per test and engine, counted over the tests that hold a
    # language rule.
    my %seen;
    my %stat = rules => @rules.elems, divergences => @div.elems, unsure => @rules.grep({ !.sure }).elems,
               tests => 0, confirmed => 0, own => 0, 'fam-full' => 0, 'fam-part' => 0,
               'rakupp-pass' => 0, 'rakupp-no' => 0, 'rakupp-skip' => 0,
               'rakudo-pass' => 0, 'rakudo-fail' => 0, 'rakudo-timeout' => 0;
    for @rules -> $c {
        next if %seen{$c.test}++;
        %stat<tests>++;
        %stat<confirmed>++ if $c.confirmed;
        if $c.family {
            %stat{ $c.agree == $c.nprobes ?? 'fam-full' !! 'fam-part' }++;
            next;
        }
        %stat{ $c.rakupp eq 'pass' ?? 'rakupp-pass' !! $c.rakupp eq 'skip' ?? 'rakupp-skip' !! 'rakupp-no' }++;
        if    $c.rakudo eq 'pass'    { %stat<rakudo-pass>++ }
        elsif $c.rakudo eq 'timeout' { %stat<rakudo-timeout>++ }
        elsif $c.own                 { %stat<own>++ }
        else                         { %stat<rakudo-fail>++ }
    }

    my $out = 'out' ~ (%SITE<out-dir> // base());
    die "out/ missing — run build.raku first, which owns it" unless 'out'.IO.d;
    if $out.IO.d { run('rm', '-rf', $out) }
    mkdir $out;

    $VERSION = asset-version();

    for @(%SITE<areas>) -> %a {
        next unless %by-area{ %a<slug> }:exists;
        write-page("$out/{%a<slug>}/index.html",
            page-shell(%a<title> ~ ' — ' ~ %SITE<title>,
                       render-area(%a, %by-area{ %a<slug> }), nav-html(%count, %a<slug>)));
    }
    write-page("$out/index.html",
        page-shell(%SITE<title>, render-home(%stat, %count), nav-html(%count, ''), :home));
    write-page("$out/reading/index.html",
        page-shell('How to read a case — ' ~ %SITE<title>, render-reading(%stat), nav-html(%count, 'reading')));
    write-page("$out/divergences/index.html",
        page-shell('Where Raku++ differs on purpose — ' ~ %SITE<title>,
                   render-divergences(@div), nav-html(%count, 'divergences')));
    write-page("$out/open/index.html",
        page-shell('Not confirmed on both engines — ' ~ %SITE<title>,
                   render-open(@rules), nav-html(%count, 'open')));

    spurt "$out/search-index.json", search-index(@all);

    say "built {%count.elems} area pages into $out/  ({@rules.elems} rules from {%stat<tests>} tests, " ~
        "{@div.elems} divergences)";
    say "tests: {%stat<confirmed>} confirmed on both engines of {%stat<tests>}; Raku++ passes " ~
        "{%stat<rakupp-pass>}, does not {%stat<rakupp-no>}, not run {%stat<rakupp-skip>}; Rakudo passes {%stat<rakudo-pass>}, does not " ~
        "{%stat<rakudo-fail>}, times out {%stat<rakudo-timeout>}, cannot run {%stat<own>}; families " ~
        "{%stat<fam-full>} full, {%stat<fam-part>} partial";
}
