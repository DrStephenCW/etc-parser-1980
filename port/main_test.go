package main

import (
	"bytes"
	"strings"
	"testing"
)

// Demos from the February 14, 1980 progress report (FEB14.RNO), which was
// written with the February version of ETC. The surviving code and
// dictionary are from March 9, 1980. Where the March dictionary changed a
// word's English (KISS became "SOME CHOCOLATE"), the expected text below
// has that one change and says so.
var paperDemos = []struct {
	name     string
	sentence string
	fix      bool
	want     string
}{
	{"got-receive", "JOHN GOT A BOOK FROM MARY", false, `
Summary:
----------------
 (ATRANS (ACTOR JOHN) (OBJECT BOOK) (TO JOHN) (FROM MARY))
------
 JOHN GOT THE BOOK FROM MARY
------
 JEAN A RECU LE LIVRE DE MARIE
`},
	{"got-cause", "JOHN GOT MARY TO KISS HIM", false, `
Summary:
----------------
 (CAUSED (ACTOR JOHN)
         (EFFECT (MOVEB (ACTOR MARY) (OBJECT (LIPS MARY)) (TO JOHN))))
------
 MARY KISSED JOHN BECAUSE OF JOHN
------
 MARIE A EMBRASSE JEAN AU CAUSE DE JEAN
`},
	{"got-passive", "JOHN GOT KISSED BY MARY", false, `
Summary:
----------------
 (MOVEB (ACTOR MARY) (OBJECT (LIPS MARY)) (TO JOHN))
------
 MARY KISSED JOHN
------
 MARIE A EMBRASSE JEAN
`},
	// paper: "JOHN GAVE CHOCOLATE TO MARY"
	{"kiss-two-ways", "JOHN GAVE MARY A KISS", false, `
Summary:
----------------
 (ATRANS (ACTOR JOHN) (OBJECT KISS) (TO MARY) (FROM JOHN))
------
 JOHN GAVE SOME CHOCOLATE TO MARY
------
 JEAN A DONNE DU CHOCOLATE A MARIE
----------------
 (MOVEB (ACTOR JOHN) (OBJECT (LIPS JOHN)) (TO MARY))
------
 JOHN KISSED MARY
------
 JEAN A EMBRASSE MARIE
`},
	// the "prize sentence"; needs -fix with the March code
	{"prize", "JOHN GAVE MARY A KISS AND SHE ATE IT", true, `
Summary:
----------------
 (ATRANS (ACTOR JOHN) (OBJECT KISS) (TO MARY) (FROM JOHN))
 (INGEST (ACTOR MARY) (OBJECT KISS))
------
 JOHN GAVE SOME CHOCOLATE TO MARY
 MARY ATE SOME CHOCOLATE
------
 JEAN A DONNE DU CHOCOLATE A MARIE
 MARIE A MANGE DU CHOCOLATE
`},
	// pronoun resolution; needs -fix with the March code
	{"pronouns", "MARY GAVE JOHN THE BALL AND SHE HIT IT TO HIM", true, `
Summary:
----------------
 (ATRANS (ACTOR MARY) (OBJECT BALL) (TO JOHN) (FROM MARY))
 (PTRANS (ACTOR MARY)
         (OBJECT BALL)
         (TO JOHN)
         (FROM MARY)
         (INST (PROPEL (ACTOR MARY) (OBJECT BALL) (TO JOHN))))
------
 MARY GAVE THE BALL TO JOHN
 MARY MOVED THE BALL TO JOHN BY HITTING IT
------
 MARIE A DONNE LE BALL A JEAN
 MARIE A FRAPPE LE BALL A JEAN
`},
}

func run(t *testing.T, sentence string, fix bool, gabby int) string {
	var out bytes.Buffer
	p, err := NewParser(defLSP, &out)
	if err != nil {
		t.Fatal(err)
	}
	p.Fix = fix
	if fix {
		p.Load(moreLSP)
	}
	p.Gabby = gabby
	p.ETC(words(sentence))
	return out.String()
}

func TestPaperDemos(t *testing.T) {
	for _, d := range paperDemos {
		got := run(t, d.sentence, d.fix, 0)
		if strings.TrimSpace(got) != strings.TrimSpace(d.want) {
			t.Errorf("%s: %s\n got:\n%s\nwant:\n%s", d.name, d.sentence, got, d.want)
		}
	}
}

// EXMP.RNO (11 Mar 1980) walks "john gave mary a book" and "john gave mary
// to the king" through the March rules. KING is not in DEF.LSP, so SUSAN
// stands in.
func TestExmp(t *testing.T) {
	for _, c := range []struct{ s, want string }{
		{"JOHN GAVE MARY A BOOK", "(ATRANS (ACTOR JOHN) (OBJECT BOOK) (TO MARY) (FROM JOHN))"},
		{"JOHN GAVE MARY TO SUSAN", "(ATRANS (ACTOR JOHN) (OBJECT MARY) (TO SUSAN) (FROM JOHN))"},
	} {
		for _, fix := range []bool{false, true} {
			got := run(t, c.s, fix, 0)
			if !strings.Contains(got, c.want) || strings.Count(got, "----------------") != 1 {
				t.Errorf("%s (fix=%v):\n%s", c.s, fix, got)
			}
		}
	}
}

// The 1980 slips, kept by default.
func TestMarchQuirks(t *testing.T) {
	got := run(t, "JOHN GAVE MARY A KISS AND SHE ATE IT", false, 0)
	if strings.Contains(got, "ATRANS") {
		t.Errorf("expected the 1980 code to lose the ATRANS:\n%s", got)
	}
	got = run(t, "MARY GAVE JOHN THE BALL AND SHE HIT IT TO HIM", false, 0)
	if !strings.Contains(got, "(OBJECT $TO)") {
		t.Errorf("expected IT to resolve to $TO in the 1980 code:\n%s", got)
	}
}

// The paper's claim that the clauses can come in either order.
func TestClauseOrder(t *testing.T) {
	a := run(t, "JOHN TOLD MARY THAT BILL GAVE SUSAN THE BOOK", true, 0)
	b := run(t, "BILL GAVE SUSAN THE BOOK, JOHN TOLD MARY", true, 0)
	want := "JOHN TOLD MARY THAT BILL GAVE THE BOOK TO SUSAN"
	if !strings.Contains(a, want) || !strings.Contains(b, want) {
		t.Errorf("clause order:\n%s\n%s", a, b)
	}
}

func TestGabbyRuns(t *testing.T) {
	for _, d := range paperDemos {
		for g := 1; g <= 2; g++ {
			if out := run(t, d.sentence, d.fix, g); !strings.Contains(out, "Applying BEST") {
				t.Errorf("gabby %d: no trace for %s", g, d.sentence)
			}
		}
	}
}

func TestMorph(t *testing.T) {
	var out bytes.Buffer
	p, _ := NewParser(defLSP, &out)
	for w, want := range map[string]string{
		"KISSED": "(KISS PAST)", "GAVE": "(GIVE PAST)", "SWATTED": "(SWAT PAST)",
		"KISSING": "(KISS PROGRESSIVE)", "KICKS": "(KICK PRESENT)", "THE": "(THE ROOT)",
		"SAW": "(SEE PAST)", "WALKING": "(WALK PROGRESSIVE)",
	} {
		if got := prin1(p.morph(Sym(w))); got != want {
			t.Errorf("MORPH(%s) = %s, want %s", w, got, want)
		}
	}
}

// -fix: a pronoun with nothing to refer to gets a stand-in (2026 addition).
func TestDefaultReferent(t *testing.T) {
	for s, want := range map[string]string{
		"HE ATE THE BOOK":     "(INGEST (ACTOR MALE-PERSON) (OBJECT BOOK))",
		"SHE KISSED HIM":      "SOME WOMAN KISSED SOME MAN",
		"JOHN GAVE IT TO HER": "JOHN GAVE SOMETHING TO SOME WOMAN",
	} {
		if got := run(t, s, true, 0); !strings.Contains(got, want) {
			t.Errorf("%s:\n%s", s, got)
		}
	}
	if got := run(t, "HE ATE THE BOOK", false, 0); !strings.Contains(got, "(ACTOR -1)") {
		t.Errorf("1980 mode should leave -1:\n%s", got)
	}
}

// -fix: relative clauses (2026 addition).
func TestRelativeClauses(t *testing.T) {
	got := run(t, "HE ATE THE KISS SHE GAVE HIM", true, 0)
	if !strings.Contains(got, "SOME WOMAN GAVE SOME CHOCOLATE TO SOME MAN") || strings.Count(got, "----------------") != 1 {
		t.Errorf("kiss she gave him:\n%s", got)
	}
	// the 14 Feb 1980 relative clause demo: English and French lines match the paper
	got = run(t, "THE BOOK MARY SAW WAS GIVEN TO SUSAN", true, 0)
	for _, want := range []string{
		" MARY SAW THE BOOK\n SOMEONE GAVE THE BOOK TO SUSAN\n",
		" MARIE A VU LE LIVRE\n QUELQU'UN A DONNE LE LIVRE A SUZANNE\n",
	} {
		if !strings.Contains(got, want) {
			t.Errorf("book Mary saw: want %q in\n%s", want, got)
		}
	}
}

// MORE.LSP: BEATING -> BEAT -> PROPEL, the EXMP paper's "gave ... a beating".
func TestBeating(t *testing.T) {
	if got := run(t, "JOHN GAVE BILL A BEATING", true, 0); !strings.Contains(got, " JOHN BEAT BILL\n") {
		t.Errorf("beating:\n%s", got)
	}
}

// The 1980 garden-path example: a baseball bat (REQUIRE keeps out the
// vampire bat), a possessive, and HE finding the owner.
func TestDracula(t *testing.T) {
	got := run(t, "COUNT DRACULA'S BAT BROKE WHEN HE DOUBLED TO LEFT FIELD", true, 0)
	for _, want := range []string{" COUNT DRACULA OWNED THE BAT\n", " THE BAT BROKE\n", " COUNT DRACULA HIT A DOUBLE TO THE FIELD\n"} {
		if !strings.Contains(got, want) {
			t.Errorf("dracula: missing %q in\n%s", want, got)
		}
	}
}
