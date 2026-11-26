# The files as found

These are the files from the ICS 260 (Winter Quarter 1980) folders on a
PDP-10 backup tape from UC Irvine, byte for byte. Nothing in this folder has
been changed.

Account files (ACCESS.LOG, ACCESS.USR, SWITCH.INI), a stray HELLO.EXE, and
two older 1979 experiments in the same account (DEMON.LSP, EVAL.MLI) are not
included. The Micro Arthur files from the same course are in their own blog
post.

## code/ (account [2347,4])

| File | Date | What it is |
|---|---|---|
| ETC.MLI | 1 Mar 1980 | The one-file February version of the parser (partial CDs like `[TO 1]`, noun groups) |
| ETC.LAP | 21 Feb 1980 | That version, compiled (LAP is PDP-10 Lisp assembly) |
| OLDETC.MLI | 6 Feb 1980 | An earlier copy |
| TOP.MLI | 5 Mar 1980 | March version: top loop, ETC, printing |
| INTEG.MLI | 9 Mar 1980 | March version: INTEGRATE, the rules |
| CDAUX.MLI | 9 Mar 1980 | March version: slot filling, DW/DS word definitions |
| BEST.MLI | 5 Mar 1980 | March version: pick the parse with the fewest open slots |
| MORPH.MLI / .LAP | 1 Feb 1980 | Strip -S, -ED, -ING; irregular verbs |
| PRON.MLI / .LAP | 9 Feb 1980 | Pronoun resolution by attributes (gender) |
| GEN.MLI | 5 Mar 1980 | English and French generation from CD (GEN.LAP is 18 Feb) |
| KNOW.MLI / .LAP | 21 Feb 1980 | Two inference rules (used only by the February version) |
| DEF.LSP | 9 Mar 1980 | The dictionary: 43 words, in UCI LISP with `~` comments and `[ ]` super-brackets |
| MAPSL.MLI | 1 Mar 1980 | A small helper |
| SLR.MLI | 6 Mar 1980 | An SLR(1) expression parser, a separate exercise |
| MIC.MIC | 5 Mar 1980 | Runs the March version: `(MLISP TOP INTEG CDAUX MORPH PRON GEN BEST)`, `(DSKIN DEF)`, `(TOP)` |
| CPD.MIC | 21 Feb 1980 | Runs the compiled February version |
| LC.MIC, F.MIC, PR.MIC | Feb-Mar 1980 | Compile and print listings |

## papers/ (accounts [2347,3] and [2360,4])

RUNOFF sources (.RNO). Readable Markdown translations are in [../papers](../papers).
POSS.MLI (29 Jan 1980) is a small possessive ('s) splitter found with the papers.
