# ETC, an English-to-Conceptual-Dependency parser (1980)

ETC ("English To Cd") is a natural-language parser that Stephen Whitehill and
Stephen Willson wrote together at UC Irvine in Winter Quarter 1980, for ICS 260,
the graduate AI and natural language course. It reads an English sentence and
produces its meaning in Roger Schank's **Conceptual Dependency** (CD), then
prints that meaning back as English and as French. Every paper and the
program's own banner say "By Stephen Whitehill and Stephen Willson,
Copyright (c) 1980". (Stephen Willson is now Stephen Clarke-Willson.)

The code is MLISP, an Algol-like front end for Lisp, running on UCI LISP on
the UCI PDP-10. It came back from a 1980 backup tape along with about a dozen
short papers the two wrote about it. This repository holds the files as
found, readable translations of the papers, and a Go port that runs.

## What Conceptual Dependency is

Schank's idea was that sentences with the same meaning should get the same
representation, whatever words they use. CD writes meaning with a few
primitive acts: ATRANS (transfer of possession, as in *give*), PTRANS (move
something), PROPEL (apply force), MTRANS (pass on information, as in *tell* or
*see*), MOVEB (move a body part), INGEST (eat) and a few others. Each act has
slots such as ACTOR, OBJECT, TO and FROM, filled by "picture producers" (PPs),
which are roughly the nouns. "John gave Mary a book" and "Mary got a book
from John" both become an ATRANS of the book from John to Mary.

## What was new about ETC

The CD parsers of the time, ELI, McELI and CA from Schank's group at Yale,
attached small programs to each word. Those programs set up *expectations*
("after *give*, look for a recipient and an object") that later words
satisfied. ETC dropped the word programs. In ETC each word carries only its
possible meanings, as CD templates, and a handful of general rules say how
two meanings can be combined. In the words of the paper, "Our parser had
rules which defined how different MEANINGS could interact."

The templates mark their open slots with numbers. `-1` means "the nearest PP
before me" and `1` means "the next PP after me". Here is *give* from the
dictionary, with its English and French templates:

    (DW GIVE
        [ATRANS (ACTOR -1)
                (OBJECT 1)
                (TO $TO)
                (FROM -1)
                (FRENCH (ACTOR "A DONNE" OBJECT "A" TO))
                (ENGLISH (ACTOR "GAVE" OBJECT "TO" TO))]
        [DO (ACTOR -1)
            (OBJECT 1)] )

The parser reads left to right and keeps a list of stacks, one per reading
still alive. Each word's senses are pushed on every stack and the top two
items are integrated: a PP below an action fills its `-1` slots, a PP above
an action fills its `1` slot (or, as a second reading, the open `$TO` slot,
which is how both "gave Mary a book" and "gave Mary to Susan" work), and an
undefined action `DO` merges into a real one. A reading whose new word fits
nowhere is dropped. If every reading would be dropped, they are all kept
and the word is just pushed. At the end BEST keeps the readings with the
fewest open slots. Words the dictionary doesn't know (*the*, *a*, *and*) are
skipped, and the only syntax used is word order.

So "John gave Mary a kiss" comes out two ways, as John giving Mary a
chocolate kiss and as John kissing Mary. "John gave Mary a kiss and she ate
it" comes out one way, because *it* has to be something without a gender,
and that rules out the kissing reading. The paper also points out that
"Sam gave Susan the book, John told Mary" parses the same way as "John told
Mary that Sam gave Susan the book", because the two meanings fit together in
only one way. (SAM is not in the dictionary, so try that one in the port
with BILL.) The same paper adds that nothing in the method depends on CD:
"Any knowledge representation with any number of primitives could have
served as the output of this parser."

Other parts: MORPH strips -S, -ED and -ING and knows irregular verbs (GAVE,
GOT, SAW), PRON resolves *he*, *she*, *it* by gender against the meanings
already built, and GEN prints each CD in English and French from templates in
the dictionary. The French and English were, the authors wrote, "merely for
debugging and display purposes". All of the French came from Whitehill,
who knew some; printing a second language was an easy extra check that a
parse really was right. The dictionary has 43 words.

## The papers

Translated from RUNOFF to Markdown; the originals are in
[original/papers](original/papers).

| Paper | Date | Authors |
|---|---|---|
| [Notes on our parser, ETC](papers/PAPER1.md) ([revised](papers/PAPER2.md)), two unfinished drafts that stop mid-way | 1 Feb 1980 | Whitehill and Willson |
| [The ETC Parser](papers/PAPER3.md) | 4 Feb 1980 | Whitehill and Willson |
| [Further thoughts on the ETC parser](papers/FEB13.md) (world knowledge, "John smoked the pot") | 13 Feb 1980 | Whitehill and Willson |
| [Progress report with session logs](papers/FEB14.md) ([shorter draft](papers/JOKE.md)) | 14 Feb 1980 | Whitehill and Willson |
| [A Project Proposal](papers/FEB22.md) (when understanders make inferences) | 22 Feb 1980 | Willson |
| [Object Specification and Representation in an Understander](papers/MAR7.md) | 7 Mar 1980 | Willson |
| [The Control Structure of the Parser](papers/CONTRL.md) | 8 Mar 1980 | (unsigned) |
| [On Garden Path Sentences](papers/GARDEN.md) | 10 Mar 1980 | Willson |
| [The Role of Inference in Parsing](papers/ARGU.md) | 11 Mar 1980 | Whitehill |
| [Explicit ambiguity: three "gave" sentences](papers/EXMP.md) | 11 Mar 1980 | (unsigned) |
| [Prepositions as a limited form of expectation](papers/PREP.md) | 11 Mar 1980 | (unsigned) |
| [The ETC Parser, revised](papers/PAPER4.md) | 11 Mar 1980 | Whitehill and Willson |
| [Making Inferences from Partial CD's](papers/MAR13.md) | 13 Mar 1980 | Whitehill and Willson |

The garden path paper's sentences ("Count Dracula's bat broke when he
doubled to left field") were, it says, devised by the two of them in about
forty-five minutes. They illustrate a theory and were never input to ETC,
whose 1980 dictionary covers only the John-and-Mary sentences in the logs.
In 2026 the words were added so ETC can try it (see "Count Dracula" below).

## Two versions

The tape has two versions of the program.

- **February** (ETC.MLI, compiled as ETC.LAP on 21 Feb). One file. Prepositions
  are "partial CDs" such as `[TO 1]`, and it has noun groups. This is the
  version that made the session logs in the 14 February report. Its
  dictionary did not survive, because DEF.LSP was later rewritten.
- **March** (TOP, INTEG, CDAUX, BEST and friends, 5 to 9 March, run by
  MIC.MIC). Prepositions become `(PREP $TO)` markers that wait for their
  object, as the PREP and EXMP papers describe. Its dictionary is the
  surviving DEF.LSP of 9 March.

The port follows the March version, since that is the one with a dictionary.

## Running it

    cd port
    go build -o etc .        (or use etc.exe on Windows)
    ./etc                    the March 1980 code, as is
    ./etc -fix               three repairs plus a few 2026 additions (below)
    ./etc -gabby 2           trace every integration, as 1980's GABBY mode did
    ./etc -fix -e < testdata/paper.in    replay the report's sentences

At the `!` prompt, type a sentence. A number sets the GABBY debug level,
`!` repeats the last sentence and `HELP` lists the words it knows.

    !JOHN GOT MARY TO KISS HIM

    Summary:
    ----------------
     (CAUSED (ACTOR JOHN)
             (EFFECT (MOVEB (ACTOR MARY) (OBJECT (LIPS MARY)) (TO JOHN))))
    ------
     MARY KISSED JOHN BECAUSE OF JOHN
    ------
     MARIE A EMBRASSE JEAN AU CAUSE DE JEAN

`go test` replays the 14 February session logs and the EXMP walkthrough.

### In a browser

[port/site](port/site) is the same Go code compiled to WebAssembly, with a
page that shows the whole dictionary in a panel and steps through a parse
word by word: the senses each word pushes, the rules that fire, every
reading still alive, and BEST's scores at the end. Build it with
`./build-site.sh`. [port/deploy](port/deploy) holds the ready-to-serve
copy (index.html, etc.wasm, wasm_exec.js): put the three files in any
folder of a static web server. For a quick look,
`cd port/deploy && python3 -m http.server`.

### More words (2026)

The 1980 dictionary has 43 words, since storage was expensive and every
entry was typed by hand. `-fix` also loads [port/MORE.LSP](port/MORE.LSP),
a 2026 word file with about 380 more entries in the same format, generated
by [port/tools/make-more.py](port/tools/make-more.py). Most are synonyms
made with DS, the 1980 "short way of defining synonyms", which copies a
word's definition. A synonym therefore gets the same meaning, which is the
point of Conceptual Dependency:

    !JOHN HANDED MARY A NOVEL
     (ATRANS (ACTOR JOHN) (OBJECT BOOK) (TO MARY) (FROM JOHN))
     JOHN GAVE THE BOOK TO MARY

    !MARY GUZZLED THE BEER BOB BOUGHT
     MARY DRANK THE BEER
     BOB BOUGHT THE BEER FROM SOMEONE

It adds about a dozen new verbs (DRINK, THROW, HUG, BUY, SELL, HEAR, READ,
LIKE, LOVE, BEAT, ...), food, things, animals, people (THE KING, THE
WAITER), and first names with genders for the pronouns. BEAT makes the EXMP
paper's "gave ... a beating" example work: JOHN GAVE BILL A BEATING comes
out as JOHN BEAT BILL. The 2026 French
is Claude's, not Whitehill's, and the generator still writes "A LE ROI"
where French says "AU ROI". `-more=false` turns the file off, and
`-more=true` loads it without `-fix`. HELP lists every word.

### Count Dracula (2026)

The garden-path sentence now parses with `-fix`:

    !COUNT DRACULA'S BAT BROKE WHEN HE DOUBLED TO LEFT FIELD
     (POSSESS (ACTOR DRACULA) (OBJECT BAT))
     (STATECHANGE (OBJECT BAT) (STATE PHYSICAL) (NEWSTATE BROKEN))
     (PROPEL (ACTOR DRACULA) (OBJECT BALL) (TO FIELD))
     COUNT DRACULA OWNED THE BAT
     THE BAT BROKE
     COUNT DRACULA HIT A DOUBLE TO THE FIELD

It took three additions:

- **Words.** MORE.LSP defines DRACULA, BREAK (with BROKE and BROKEN),
  DOUBLE (to hit a double), FIELD, and BAT with two senses, a vampire bat
  and a baseball bat.
- **REQUIRE.** A definition can say what its slots need, using the
  attributes on nouns that the 13 Feb paper and the argument paper discuss.
  BREAK needs an OBJECT that is not alive, and DOUBLE needs a living ACTOR.
  BEST adds 5 for each failed requirement, so the vampire bat loses. A
  1980 reader would have been just as happy with the other garden path.
- **Possessives.** X'S Y becomes (POSSESS (ACTOR X) (OBJECT Y)), after the
  1980 POSS.MLI idea, and X is taken out of the sentence. A pronoun that
  finds nothing on the stack may still refer to that owner, which is how
  HE becomes COUNT DRACULA.

LEFT is skipped because ETC has no way to build noun groups such as
"left field". WHEN is skipped too, so the two clauses are just listed.

## How close it comes to 1980

The report's logs were made with the February program, and the code that
survives is from March. Here is how the March code does on them:

| Sentence from the 14 Feb report | March code as is | With `-fix` |
|---|---|---|
| JOHN GOT A BOOK FROM MARY | matches | matches |
| JOHN GOT MARY TO KISS HIM | matches | matches |
| JOHN GOT KISSED BY MARY | matches | matches |
| JOHN GAVE MARY A KISS (two readings) | matches* | matches* |
| JOHN GAVE MARY A KISS AND SHE ATE IT | loses the first clause | matches* |
| MARY GAVE JOHN THE BALL AND SHE HIT IT TO HIM | *it* becomes `$TO` | matches |
| THE BOOK MARY SAW WAS GIVEN TO SUSAN | garbled | English and French match |

\* "SOME CHOCOLATE" where the log says "CHOCOLATE": the March dictionary
changed the English for KISS.

"Matches" means the whole Summary block, line breaks included, is the same
as the paper's. The March code looks like work in progress. INTEG.MLI has
comments such as `% MAYINTEG ? %`, `% AMBIGUATE ? %` and
`% WATCH OUT FOR AMBIG !! %` at exactly the places where it goes wrong.
`-fix` makes three small repairs:

1. REPLOBJ was changed to return a list of alternative readings, so "gave
   Mary" could mean either the object or the recipient. The PP rule still
   appended the rest of the stack to that list, which turned the earlier
   clause into a bogus "reading". With `-fix` each alternative keeps the
   rest of its stack.
2. The relative-clause rule has the same problem and conses the whole list
   of alternatives onto the stack as if it were one meaning. With `-fix` it
   branches over them.
3. PRON lets *it* (gender none) match an open `$TO` slot, since `$TO` has no
   gender either. The test for `$` variables in VARIABLE was commented out
   in March. With `-fix` pronouns skip `$` slots.

`-fix` also adds one thing that isn't a repair. In the 1980 code a pronoun
with nothing to refer to ("HE ATE THE BOOK" on its own) stays an empty
`-1` slot and is printed as `-1`. With `-fix` it becomes a stand-in with the
pronoun's gender, MALE-PERSON, FEMALE-PERSON or SOMETHING, so the parse
still shows the pronoun was recognized ("SOME MAN ATE THE BOOK"). BEST
still counts a stand-in as an open slot, so a reading where the pronoun
found a real referent wins, as in 1980. This was Stephen's suggestion in 2026.

`-fix` also handles relative clauses, another 2026 addition. The March
rule for them is the one in repair 2, and it was never finished. Three
changes make "HE ATE THE KISS SHE GAVE HIM" and the report's "THE BOOK MARY
SAW WAS GIVEN TO SUSAN" work:

- After the whole sentence is read, an open `1` or `2` slot left in a
  meaning is filled with the OBJECT of the meaning just before it, which is
  the head noun of the relative clause ("the kiss [that] she gave him").
- BEST weighs what is still open: an open numbered slot is a missing
  required role and counts 2, an open preposition slot such as `$TO` counts
  1, and the agent of a passive (`$BY`) counts 0, since "was given to
  Susan" doesn't have to say by whom.
- An open slot is printed as SOMEONE or SOMETHING (QUELQU'UN, QUELQUE
  CHOSE), the way the February program printed one.

With these, the English and French of the book demo match the report.
The CD line still shows `$BY` where the report has `-1`. Not every relative
clause works. "MARY KISSED THE LION JOHN SAW" comes out as "JOHN SAW THAT
MARY KISSED THE LION", because BEST also prefers fewer separate meanings.

Other notes on the port:

- MLISP's `INP` is not defined in any of these files, so it is taken to be
  "occurs anywhere inside", which is how the code uses it.
- When something goes wrong in 1980 mode, UCI LISP took the CDR of an atom
  to be its property list. The port uses NIL instead, so a garbled parse may
  not be garbled in exactly the 1980 way.
- Punctuation is dropped from the input. A line starting with `(` was
  evaluated as Lisp in 1980; the port says so and ignores it.
- The pretty-printer breaks lines at 79 columns, which reproduces the line
  breaks in the report.

## Afterword

Micro Arthur, a small story-understanding program by the same two authors
from the same course, is described in
[a post on Stephen's blog](https://drstephencw.blogspot.com/2026/11/micro-arthur-and-conceptual-dependency.html). Willson's
Pseudo-Steve (1980) is at
[DrStephenCW/pseudo-steve-1980](https://github.com/DrStephenCW/pseudo-steve-1980),
and his 1981 Ada parser in Lisp is at
[DrStephenCW/ada-parser-1981](https://github.com/DrStephenCW/ada-parser-1981).

This recovery project was done with Claude Opus 5.5 Medium Effort guided by
Stephen Clarke-Willson.
