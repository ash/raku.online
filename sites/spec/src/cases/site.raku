# Configuration for the Cases site — EVAL'd by cases.raku.
#
# An area is the top level of the menu. Every rule in src/data/cases.tsv names
# one of these slugs; a rule whose area is not listed here stops the build.
{
    title    => 'Raku Cases',
    tagline  => 'Rules of Raku learned one case at a time: each was found by fixing something, and each names the test that holds it.',
    base     => '/spec/cases',   # URL
    out-dir  => '/cases',        # path inside out/, which is mounted at /spec
    spec-base  => '/spec',
    rules-base => '/spec/rules',
    theme-dir  => '../../../theme',
    repo       => 'https://github.com/ash/raku.online/tree/main/sites/spec',
    rakupp     => 'https://github.com/ash/rakupp',
    oracle     => 'Rakudo 2026.11',
    engine     => 'Raku++ 5.11.0-81',       # a clean build of rakupp commit ed20744b
    extracted  => '29 November 2026',
    # Records about Raku++ alone (a crash, speed, a backend) stay out of
    # src/data/cases.tsv; the reading page says how many the extraction made.
    engine-only => 405,

    areas => [
        { slug => 'syntax',                title => 'Syntax & parsing',
          blurb => 'How source text is read: terms and operators, quoting, comments, statement ends, what binds to what.' },
        { slug => 'compile-time-errors',   title => 'Compile-time errors',
          blurb => 'What is refused before the program runs, and which exception says so.' },
        { slug => 'operators',             title => 'Operators',
          blurb => 'Infixes, prefixes, metaoperators, adverbs, and user-declared operators.' },
        { slug => 'signatures-dispatch',   title => 'Signatures & dispatch',
          blurb => 'Binding arguments to parameters, slurpies, traits, and which multi candidate wins.' },
        { slug => 'types-coercion',        title => 'Types & coercion',
          blurb => 'Type objects, definedness, smileys, subsets, enums, and what converts to what.' },
        { slug => 'containers-assignment', title => 'Containers & assignment',
          blurb => 'Scalars, binding against assignment, defaults, `Nil`, Proxy, itemization.' },
        { slug => 'lists-laziness',        title => 'Lists & laziness',
          blurb => 'Lists, Arrays, Seqs, ranges, flattening, and when a block actually runs.' },
        { slug => 'hashes-sets',           title => 'Hashes & sets',
          blurb => 'Hash, Map, Pair, object hashes, and the Set, Bag and Mix family.' },
        { slug => 'strings-unicode',       title => 'Strings & Unicode',
          blurb => 'Str methods, graphemes, normalization, encodings, Blob and Buf.' },
        { slug => 'numerics',              title => 'Numerics',
          blurb => 'Int, Rat, Num, Complex: arithmetic, rounding, overflow, and parsing numbers.' },
        { slug => 'stringification',       title => 'Stringification',
          blurb => 'What `.gist`, `.raku`, `.Str` and `say` print for each kind of value.' },
        { slug => 'regex-grammar',         title => 'Regexes & grammars',
          blurb => 'Matching, captures, longest-token ranking, adverbs, and grammar methods.' },
        { slug => 'oo-roles-mop',          title => 'Classes, roles & the MOP',
          blurb => 'Attributes, construction, inheritance, role composition, and the metaobject protocol.' },
        { slug => 'scoping-phasers',       title => 'Scoping & phasers',
          blurb => 'Lexical, dynamic, package and state variables, and the blocks that run at a set moment.' },
        { slug => 'exceptions-control',    title => 'Exceptions & control flow',
          blurb => 'Failures, `try` and `CATCH`, control exceptions, `return`, `next`, `last`.' },
        { slug => 'concurrency',           title => 'Concurrency',
          blurb => 'Promise, Supply, Channel, `react` and `whenever`, locks and threads.' },
        { slug => 'io-process',            title => 'I/O & processes',
          blurb => 'Paths, handles, sockets, `run`, `shell` and `Proc::Async`.' },
        { slug => 'modules',               title => 'Modules',
          blurb => '`use`, `need`, `require`, exports and imports, and how a distribution is found.' },
        { slug => 'native-ffi',            title => 'Native types & NativeCall',
          blurb => 'Native ints, nums and arrays, and calling C.' },
        { slug => 'datetime',              title => 'Dates & times',
          blurb => 'Date, DateTime, Instant, Duration.' },
        { slug => 'rakuast',               title => 'RakuAST',
          blurb => 'The syntax tree as objects: building, printing and running it.' },
        { slug => 'other',                 title => 'Everything else',
          blurb => '`MAIN` and its usage message, Pod, `Test`, and what fits nowhere above.' },
    ],
}
