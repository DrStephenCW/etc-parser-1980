package main

// A transliteration of ETC ("English To Cd"), Stephen Whitehill and
// Stephen Willson, ICS 260, UC Irvine, Winter 1980. This follows the
// March 1980 MLISP files TOP.MLI, INTEG.MLI, CDAUX.MLI, BEST.MLI,
// MORPH.MLI, PRON.MLI and GEN.MLI, the set loaded by MIC.MIC, which is
// the set that matches the surviving dictionary DEF.LSP (9 Mar 1980).
// Function names and comments follow the originals.

import (
	"fmt"
	"io"
	"sort"
	"strings"
)

type Parser struct {
	props    map[Sym]map[string]Value
	Gabby    int          // GABBY: 0 quiet, 1 per-word stacks, 2 every integration
	Fix      bool         // repair two list-structure slips (see README)
	poss     []possessive // owners taken out by the possessive pass (-fix)
	LangList []Sym
	AllLangs []Sym

	Trace *Trace // when set, ETC records each step for the web page

	out    io.Writer
	col    int
	indlev int
	depth  int
}

// Load reads more word definitions (DW, DA, IRREG, DS forms).
func (p *Parser) Load(defs string) error {
	forms, err := readAll(defs)
	if err != nil {
		return err
	}
	for _, f := range forms {
		p.evalDef(f)
	}
	return nil
}

func NewParser(defs string, out io.Writer) (*Parser, error) {
	p := &Parser{
		props:    map[Sym]map[string]Value{},
		LangList: []Sym{"CD", "ENGLISH", "FRENCH"},
		AllLangs: []Sym{"CD", "ENGLISH", "FRENCH", "REQUIRE"}, // REQUIRE: 2026, hidden like the language slots
		out:      out,
	}
	forms, err := readAll(defs)
	if err != nil {
		return nil, err
	}
	for _, f := range forms {
		p.evalDef(f)
	}
	// stand-ins for unresolved pronouns (see defaultReferent)
	for _, d := range []string{
		`(DA MALE-PERSON (GENDER MALE) (ENGLISH "SOME MAN") (FRENCH "UN HOMME"))`,
		`(DA FEMALE-PERSON (GENDER FEMALE) (ENGLISH "SOME WOMAN") (FRENCH "UNE FEMME"))`,
		`(DA SOMETHING (GENDER NIL) (ENGLISH "SOMETHING") (FRENCH "QUELQUE CHOSE"))`,
	} {
		f, _ := readAll(d)
		p.evalDef(f[0])
	}
	return p, nil
}

func (p *Parser) put(s Value, prop string, v Value) {
	sym, ok := s.(Sym)
	if !ok {
		return
	}
	if p.props[sym] == nil {
		p.props[sym] = map[string]Value{}
	}
	p.props[sym][prop] = v
}

func (p *Parser) get(s Value, prop string) Value {
	sym, ok := s.(Sym)
	if !ok {
		return nil
	}
	return p.props[sym][prop]
}

// evalDef handles the three FEXPRs DEF.LSP uses: DW, DA and IRREG (and DS).
func (p *Parser) evalDef(f Value) {
	switch car(f) {
	case Sym("DW"): // define word
		p.put(nth(f, 2), "DEFINITION", cddr(f))
	case Sym("DA"): // define attributes
		p.put(nth(f, 2), "ATTRIBUTES", cddr(f))
	case Sym("IRREG"):
		for _, w := range slice(cddr(f)) {
			p.put(w, "IRREG", nth(f, 2))
		}
	case Sym("DS"):
		p.put(nth(f, 2), "DEFINITION", p.getd(nth(f, 3)))
		p.put(nth(f, 2), "ATTRIBUTES", p.getatt(nth(f, 3)))
	}
}

// ---- output, in the manner of MSG ----

func (p *Parser) w(s string) {
	for _, line := range strings.SplitAfter(s, "\n") {
		if line == "" {
			continue
		}
		io.WriteString(p.out, line)
		if strings.HasSuffix(line, "\n") {
			p.col = 0
		} else {
			p.col += len(line)
		}
	}
}
func (p *Parser) nl() { p.w("\n") }
func (p *Parser) tab(n int) { // T(n): move to column n
	if p.col > n {
		p.nl()
	}
	p.w(strings.Repeat(" ", n-p.col))
}

// ---- TOP.MLI ----

// ETC parses one sentence and prints the summary.
func (p *Parser) ETC(sentence []Sym) {
	var cdlist Value // concept list is empty
	var poss []possessive
	if p.Fix {
		sentence, poss = p.possessives(sentence)
	}
	p.poss = poss
	for _, word0 := range sentence { // process one word at a time
		// an apostrophe is dropped: DRACULA'S reads as DRACULAS
		word0 = Sym(strings.ReplaceAll(string(word0), "'", ""))
		var word Value = word0
		if p.Gabby >= 1 {
			p.w("\n\nProcessing " + string(word0) + "\n")
		}
		def := p.getd(word) // get word definition
		m := p.morph(word)  // MORPH returns <root,usage>
		if p.Gabby >= 1 && !equal(word, nth(m, 1)) {
			p.w("Replacing " + princ(word) + " with " + princ(nth(m, 1)) + " (" + princ(nth(m, 2)) + ")\n")
		}
		word = nth(m, 1)
		if !equal(nth(m, 2), Sym("ROOT")) {
			def = appendL(def, p.getd(word)) // look up def. of found root word
		}
		p.traceWord(word0, word, nth(m, 2), def)
		if def == nil {
			continue
		}
		if cdlist == nil {
			var r []Value
			for _, d := range slice(def) {
				if d != nil {
					if p.Fix && isPP(d) && variable(nth(d, 2)) {
						d = list(Sym("PP"), p.defaultReferent(d)) // sentence starts with a pronoun
					}
					r = append(r, list(d))
				}
			}
			cdlist = list(r...)
		} else {
			var temp Value
			for _, c := range slice(cdlist) {
				for _, d := range slice(def) {
					if d != nil {
						temp = appendL(temp, p.mustinteg(cons(d, c)))
					} else {
						temp = appendL(temp, list(c))
					}
				}
			}
			if temp == nil {
				p.traceNote("No sense of this word fits any reading, so every reading is kept and the word is just pushed (the \"global analyser\").")
				if p.Gabby >= 2 {
					p.w("All integrates failed. Restoring stack\n")
				}
				for _, c := range slice(cdlist) {
					for _, d := range slice(def) {
						if d != nil {
							temp = appendL(temp, list(cons(d, c)))
						} else {
							temp = appendL(temp, list(c))
						}
					}
				}
			}
			cdlist = temp
		}
		p.traceStacks(cdlist)
		if p.Gabby >= 1 {
			p.printcdlist(cdlist, 10) // more debugging information
		}
	}
	if p.Gabby >= 1 {
		p.w("\n\nApplying BEST\n")
	}
	if p.Fix {
		cdlist = fillGaps(cdlist) // 2026: relative clauses like "the kiss she gave him"
	}
	p.traceFinal(cdlist)
	cdlist = p.best(cdlist) // choose best parse
	if p.Fix {
		cdlist = p.addPossessives(cdlist, poss)
	}
	p.summary(cdlist) // print summary in all languages in LANGLIST
}

func (p *Parser) printcdlist(cdl Value, col int) {
	p.nl()
	p.tab(col)
	p.w("CDLIST\n")
	for _, i := range slice(cdl) {
		p.tab(col)
		p.w("------\n")
		p.printstack(i, col)
	}
}

func (p *Parser) printstack(stack Value, col int) {
	for _, j := range slice(stack) {
		p.sprint(p.striplang(j), col)
	}
}

// striplang takes language slots out before printing a cd.
func (p *Parser) striplang(cd Value) Value {
	if atom(cd) {
		return cd
	}
	for _, l := range p.AllLangs {
		if equal(car(cd), l) {
			return nil
		}
	}
	var r []Value
	for _, i := range slice(cd) {
		if s := p.striplang(i); s != nil {
			r = append(r, s)
		}
	}
	return list(r...)
}

// defaultReferent (a 2026 addition, used with -fix) gives a pronoun that
// found nothing to refer to a stand-in with the pronoun's gender, so the
// parse still shows that the pronoun was recognized.
func (p *Parser) defaultReferent(pron Value) Value {
	switch findatt(p.getatt(nth(pron, 3)), Sym("GENDER")) {
	case Sym("MALE"):
		return Sym("MALE-PERSON")
	case Sym("FEMALE"):
		return Sym("FEMALE-PERSON")
	}
	return Sym("SOMETHING")
}

// isDefaultReferent: BEST still counts a stand-in as an open slot, so a
// reading where a pronoun found its referent wins, as it did in 1980.
func isDefaultReferent(x Value) bool {
	return x == Sym("MALE-PERSON") || x == Sym("FEMALE-PERSON") || x == Sym("SOMETHING")
}

// ---- INTEG.MLI ----

func (p *Parser) mustinteg(l Value) Value { // integrate. fail if nil returned
	p.indlev = 12
	if p.Gabby >= 2 {
		p.tab(p.indlev)
		p.w("Mandatory Integration\n")
		p.tab(p.indlev)
		p.w("Input Stack:\n")
		p.printstack(l, p.indlev+3)
		p.nl()
	}
	res := p.integrate(l)
	if p.Gabby >= 2 {
		p.showOutput(res, "None")
	}
	return res
}

func (p *Parser) mayinteg(l Value) Value { // integrate. return stack if nil returned
	p.indlev += 6
	if p.Gabby >= 2 {
		p.tab(p.indlev)
		p.w("Optional Integration\n")
		p.tab(p.indlev)
		p.w("Input Stack:\n")
		p.printstack(l, p.indlev+3)
		p.nl()
	}
	res := p.integrate(l)
	if p.Gabby >= 2 {
		p.showOutput(res, "No Change")
	}
	p.indlev -= 6
	if res != nil {
		return res
	}
	return list(l)
}

func (p *Parser) showOutput(res Value, none string) {
	p.tab(p.indlev)
	p.w("Output Stack(s):\n")
	if res == nil {
		p.tab(p.indlev + 3)
		p.w(none + "\n")
		return
	}
	for _, s := range slice(res) {
		p.printstack(s, p.indlev+3)
		p.w("\n\n")
	}
}

const maxDepth = 200 // stands in for a 1980 push-down-list overflow

// integrate integrates concepts on a stack. It returns a list of stacks.
func (p *Parser) integrate(l Value) Value {
	if cdr(l) == nil {
		return nil
	}
	p.depth++
	defer func() { p.depth-- }()
	if p.depth > maxDepth {
		return nil
	}
	cd1, cd2, cd3 := nth(l, 1), nth(l, 2), nth(l, 3)

	// pronoun case
	if isPP(cd1) && variable(nth(cd1, 2)) { // if tos is undefined pp
		var r Value
		for _, def := range slice(cdr(l)) {
			r = p.matchpp(nth(cd1, 3), def) // then search for def in past cd
			if r != nil {
				break
			}
		}
		p.traceRule("pronoun", fmt.Sprintf("%s looks back for a match and finds %s", princ(nth(cd1, 3)), princ(r)))
		s := car(l)
		if r == nil && p.Fix {
			r = p.ownerReferent(cd1) // "DRACULA'S BAT ... HE"
		}
		if r == nil && p.Fix {
			r = p.defaultReferent(cd1)
		}
		if r != nil {
			s = list(Sym("PP"), r)
		}
		return p.mayinteg(cons(s, cdr(l))) // replace tos
	}

	// relative clause case: place the pp in the subject slot for the
	// top cd and the object slot for the next cd
	if isPP(cd3) && isAct(cd1) && isAct(cd2) {
		p.traceRule("relative clause", princ(nth(cd3, 2))+" becomes the subject of "+head(cd1)+" and the object of "+head(cd2))
		x := replsubj(nth(cd3, 2), cd1)
		if x == nil {
			return nil
		}
		y := replobj(nth(cd3, 2), cd2) // WATCH OUT FOR AMBIG !!
		if y == nil {
			return nil
		}
		if p.Fix {
			var r Value
			for _, alt := range slice(y) {
				r = appendL(r, p.mayinteg(cons(x, cons(car(alt), cdddr(l)))))
			}
			return r
		}
		// 1980: Y is a list of alternative stacks, consed on as if it were a cd
		return p.mayinteg(cons(x, cons(y, cdddr(l))))
	}

	// preposition case
	if isPrep(cd1) && isAct(cd2) && findprep(nth(cd1, 2), cd2) {
		p.traceRule("preposition", princ(nth(cd1, 2))+" waits for its noun ("+head(cd2)+" has a "+princ(nth(cd1, 2))+" slot)")
		return list(l) // wait for the object of the preposition
	}
	if isPP(cd1) && isPrep(cd2) && isAct(cd3) && findprep(nth(cd2, 2), cd3) {
		p.traceRule("preposition", princ(nth(cd1, 2))+" fills the "+princ(nth(cd2, 2))+" slot of "+head(cd3))
		return p.mayinteg(cons(subst(nth(cd1, 2), nth(cd2, 2), cd3), cdddr(l)))
	}

	// PP case
	if isPP(cd1) && isAct(cd2) {
		if z1 := replobj(nth(cd1, 2), cd2); z1 != nil {
			what := "the 1 (next noun) slot"
			if length(z1) > 1 {
				what = "the 1 slot, and as a second reading the open preposition slot,"
			}
			p.traceRule("noun after action", princ(nth(cd1, 2))+" fills "+what+" of "+head(cd2))
			if p.Fix {
				var r Value
				for _, s := range slice(z1) {
					r = appendL(r, list(appendL(s, cddr(l))))
				}
				return r
			}
			// 1980: the rest of the stack is appended as extra "stacks"
			return appendL(z1, cddr(l)) // MAYINTEG ?
		}
	}
	if isPP(cd2) && isAct(cd1) {
		if inp(Num(-1), cd1) {
			p.traceRule("noun before action", princ(nth(cd2, 2))+" fills the -1 (previous noun) slots of "+head(cd1))
		}
		return p.ifcons(replsubj(nth(cd2, 2), cd1), cddr(l))
	}

	// undefined actions of differing sorts case
	if isDo(cd1) || isDo(cd2) || hasDo(cd1) || hasDo(cd2) {
		if (isAct(cd1) || isDo(cd1)) && (isAct(cd2) || isDo(cd2)) && !(isDo(cd1) && isDo(cd2)) && !(isDo(cd1) && nodo(cd2)) {
			p.traceRule("undefined action", "DO merges with "+head(cd1)+" / "+head(cd2))
		}
	}
	switch {
	case isDo(cd1) && hasDo(cd2):
		return p.ifcons(deepdo(cd2, cd1), cddr(l))
	case hasDo(cd1) && isDo(cd2):
		return p.ifcons(deepdo(cd2, cd1), cddr(l))
	case hasDo(cd1) && hasDo(cd2):
		return p.ifcons(deepdo(cd2, cd1), cddr(l))
	case hasDo(cd1) && nodo(cd2):
		return p.ifcons(deepdo(cd1, cd2), cddr(l))
	case nodo(cd1) && isDo(cd2):
		return p.ifcons(dosub(cd2, cd1), cddr(l))
	case nodo(cd1) && hasDo(cd2):
		return p.ifcons(deepdo(cd2, cd1), cddr(l))
	}
	return nil
}

func (p *Parser) ifcons(x, l Value) Value {
	if x != nil {
		return p.mayinteg(cons(x, l))
	}
	return nil
}

// ---- CDAUX.MLI ----

func isPrep(cd Value) bool { return consp(cd) && equal(car(cd), Sym("PREP")) }

func findprep(prep, cd Value) bool { return inp(prep, cd) }

// isPP returns t if cd is a pp
func isPP(cd Value) bool { return consp(cd) && equal(car(cd), Sym("PP")) }

// isAct returns t if cd is an action
func isAct(cd Value) bool { return consp(cd) && !isPP(cd) && !isPrep(cd) }

// replobj puts a pp into the object slot (1), and also, as a second
// reading, into an open dative slot ($TO or $FOR). It returns a list of
// alternative one-element stacks.
func replobj(pp, cd Value) Value {
	if !inp(Num(1), cd) {
		return nil
	}
	var r Value
	for _, prep := range []Value{Sym("$TO"), Sym("$FOR")} {
		if inp(prep, cd) {
			r = list(list(subst(pp, prep, cd)))
		}
		if r != nil {
			break
		}
	}
	return appendL(list(list(subst(pp, Num(1), cd))), r)
}

// replobj2 replaces pp into positive numbered variable
func replobj2(pp, cd Value) Value {
	for _, n := range []Num{0, 1, 2} {
		if inp(n, cd) {
			return subst(pp, n, cd)
		}
	}
	return nil
}

// replsubj: same as above for actions
func replsubj(pp, cd Value) Value {
	if inp(Num(-1), cd) {
		return subst(pp, Num(-1), cd)
	}
	return nil
}

// isDo returns t if cd is an undefined action
func isDo(cd Value) bool { return consp(cd) && equal(car(cd), Sym("DO")) }

// hasDo returns t if cd has a NESTED undefined action
func hasDo(cd Value) bool { return !isDo(cd) && consp(cd) && inp(Sym("DO"), cd) }

// nodo: ISACT but not IS or HAS do
func nodo(cd Value) bool { return isAct(cd) && !inp(Sym("DO"), cd) }

// deepdo integrates a cd into a nested undefined action
func deepdo(x, y Value) Value {
	if isDo(x) { // simple case of no nesting
		return dosub(x, y)
	}
	var r []Value // otherwise check all the slots of the cd
	for _, e := range slice(cdr(x)) {
		r = append(r, deepaux(e, y))
	}
	return cons(car(x), list(r...))
}

// deepaux: "clever recursion Whitehill style"
func deepaux(x, y Value) Value {
	if atom(x) || atom(nth(x, 2)) {
		return x
	}
	return list(car(x), deepdo(nth(x, 2), y))
}

// dosub removes interesting information from an undefined action, then
// integrates it into the defined action
func dosub(wdo, wodo Value) Value {
	newodo := wodo
	if x := findrole(Sym("ACTOR"), wdo); x != nil && !variable(x) {
		newodo = replsubj(x, newodo) // first save actor
	}
	if x := findrole(Sym("OBJECT"), wdo); x != nil && !variable(x) {
		newodo = replobj2(x, newodo) // then save object
	}
	if newodo != nil {
		return newodo
	}
	return wdo
}

// findrole finds the filler for a given slot
func findrole(r, cd Value) Value { return nth(assoc(r, cdr(cd)), 2) }

// variable: is filler a variable?
func variable(x Value) bool { return numberp(x) }

func (p *Parser) getd(w Value) Value { return p.get(w, "DEFINITION") }

// ---- BEST.MLI ----

func (p *Parser) best(l Value) Value {
	type tagged struct {
		n     int
		stack Value
	}
	var ts []tagged
	for _, s := range slice(l) {
		n := count(s)
		if p.Fix {
			p0 = p
			n = fixCount(s)
		}
		ts = append(ts, tagged{n, s})
	}
	sort.SliceStable(ts, func(i, j int) bool { return ts[i].n < ts[j].n })
	var r []Value
	for _, t := range ts {
		if t.n == ts[0].n {
			r = append(r, t.stack)
		}
	}
	return list(r...)
}

// count: SLOTS + 2*DOS + LENGTH. Lower is better.
func count(stack Value) int {
	n := 0
	var already []Value
	for _, i := range flatten(stack) {
		if numberp(i) || firstChar(i) == "$" || isDefaultReferent(i) {
			seen := false
			for _, a := range already {
				if equal(a, i) {
					seen = true
				}
			}
			if !seen {
				n++
				already = append(already, i)
			}
		} else if equal(i, Sym("DO")) {
			n += 2
		}
	}
	return n + length(stack)
}

// ---- 2026 additions, used only with -fix ----

// fillGaps handles a relative clause whose head noun is the object of the
// clause before it, as in "he ate the kiss she gave him": once the whole
// sentence is read, an open positive slot (1 or 2) left in a cd is filled
// with the OBJECT of the cd just before it.
func fillGaps(cdlist Value) Value {
	var out []Value
	for _, stack := range slice(cdlist) {
		cds := slice(stack) // top (latest) first
		for i := 0; i+1 < len(cds); i++ {
			head := findrole(Sym("OBJECT"), cds[i+1])
			if head == nil || !atom(head) || variable(head) || firstChar(head) == "$" {
				continue
			}
			for _, n := range []Num{1, 2} {
				if inp(n, cds[i]) {
					cds[i] = subst(head, n, cds[i])
					break
				}
			}
		}
		out = append(out, list(cds...))
	}
	return list(out...)
}

// fixCount is COUNT with weights: an open numbered slot is a missing
// required role (2), an open preposition slot is optional (1), and the
// agent of a passive ($BY) may go unsaid (0).
func fixCount(stack Value) int {
	n := 0
	var already []Value
	for _, i := range flatten(stack) {
		w := 0
		switch {
		case numberp(i):
			w = 2
		case i == Sym("$BY"):
			w = 0
		case firstChar(i) == "$" || isDefaultReferent(i):
			w = 1
		case equal(i, Sym("DO")):
			n += 2
			continue
		default:
			continue
		}
		seen := false
		for _, a := range already {
			if equal(a, i) {
				seen = true
			}
		}
		if !seen {
			n += w
			already = append(already, i)
		}
	}
	return n + length(stack) + 5*p0.violations(stack)
}

// p0 is the parser fixCount reads attributes from.
var p0 *Parser

// violations counts REQUIRE checks that fail anywhere in a stack: a slot
// filled with a word whose attribute has the wrong value, as in a vampire
// bat that BROKE.
func (p *Parser) violations(x Value) int {
	if p == nil || !consp(x) {
		return 0
	}
	n := 0
	if req := assoc(Sym("REQUIRE"), cdr(x)); req != nil {
		for _, r := range slice(cdr(req)) {
			filler := findrole(car(r), x)
			if filler == nil || !atom(filler) || variable(filler) {
				continue
			}
			for _, a := range slice(cdr(r)) {
				if !equal(findatt(p.getatt(filler), car(a)), nth(a, 2)) {
					n++
				}
			}
		}
	}
	for _, e := range slice(x) {
		n += p.violations(e)
	}
	return n
}

// possessive: "DRACULA'S BAT", after the 1980 POSS.MLI, which turned
// X'S Y into (POSS (ACTOR X) (OBJECT Y)) and took X'S out of the sentence.
type possessive struct {
	owner Sym
	next  Sym
}

func (p *Parser) possessives(sentence []Sym) ([]Sym, []possessive) {
	var out []Sym
	var poss []possessive
	for i, w := range sentence {
		s := string(w)
		if strings.HasSuffix(s, "'S") && i+1 < len(sentence) {
			owner := Sym(strings.TrimSuffix(s, "'S"))
			if d := p.getd(owner); d != nil && isPP(car(d)) {
				poss = append(poss, possessive{owner, sentence[i+1]})
				continue
			}
		}
		out = append(out, w)
	}
	return out, poss
}

// ownerReferent lets a pronoun refer to an owner that the possessive
// pass took out of the sentence.
func (p *Parser) ownerReferent(pron Value) Value {
	for _, ps := range p.poss {
		for _, d := range slice(p.getd(ps.owner)) {
			if r := p.matchpp(nth(pron, 3), d); r != nil {
				return r
			}
		}
	}
	return nil
}

// addPossessives adds a POSSESS meaning to each final reading, owning
// whichever sense of the possessed word that reading chose.
func (p *Parser) addPossessives(cdlist Value, poss []possessive) Value {
	if len(poss) == 0 {
		return cdlist
	}
	var out []Value
	for _, stack := range slice(cdlist) {
		flat := flatten(stack)
		for _, ps := range poss {
			def := p.getd(ps.next)
			if def == nil {
				def = p.getd(nth(p.morph(ps.next), 1))
			}
			var thing Value = ps.next
			for _, f := range flat {
				for _, d := range slice(def) {
					if isPP(d) && equal(nth(d, 2), f) {
						thing = f
						goto found
					}
				}
			}
		found:
			cd, _ := readAll(`(POSSESS (ACTOR ` + string(ps.owner) + `) (OBJECT ` + princ(thing) +
				`) (ENGLISH (ACTOR "OWNED" OBJECT)) (FRENCH (ACTOR "AVAIT" OBJECT)))`)
			stack = appendL(stack, list(cd[0])) // at the bottom: printed first
		}
		out = append(out, stack)
	}
	return list(out...)
}

// placeholder is how -fix prints a slot that was never filled.
func placeholder(slot Value, lang Sym) string {
	who := slot == Sym("ACTOR") || slot == Sym("TO") || slot == Sym("FROM")
	switch {
	case who && lang == "FRENCH":
		return "QUELQU'UN"
	case who:
		return "SOMEONE"
	case lang == "FRENCH":
		return "QUELQUE CHOSE"
	}
	return "SOMETHING"
}

// ---- MORPH.MLI ----

func (p *Parser) wordp(v Value) Value {
	if p.get(v, "DEFINITION") != nil {
		return v
	}
	return nil
}

func chars(v Value) []string {
	var r []string
	for _, c := range princ(v) {
		r = append(r, string(c))
	}
	return r
}

// morph strips endings. It returns <root,usage>.
func (p *Parser) morph(v Value) Value {
	if x := p.get(v, "IRREG"); x != nil {
		return x
	}
	x := chars(v)
	l := len(x)
	at := func(i int) string { // X[i]
		if i < 1 || i > l {
			return ""
		}
		return x[i-1]
	}
	pre := func(n int, extra ...string) Value { // READLIST(PRELIST(X,n) @ extra)
		if n < 0 {
			n = 0
		}
		if n > l {
			n = l
		}
		return p.wordp(Sym(strings.Join(x[:n], "") + strings.Join(extra, "")))
	}
	suf := func(n int) string { // SUFLIST(X,n)
		if n < 0 {
			n = 0
		}
		if n > l {
			n = l
		}
		return strings.Join(x[n:], "")
	}
	var y, usage Value
	switch {
	case at(l) == "S":
		y = pre(l - 1)
		if y == nil && at(l-1) == "E" {
			y = pre(l - 2)
		}
		if y == nil && at(l-2) == "I" && at(l-1) == "E" {
			y = pre(l-3, "Y")
		}
		if y != nil {
			usage = Sym("PRESENT")
		}
	case suf(l-2) == "ED":
		y = pre(l - 1)
		if y == nil {
			y = pre(l - 2)
		}
		if y == nil && at(l-2) == "I" && at(l-1) == "E" {
			y = pre(l-3, "Y")
		}
		if y == nil && at(l-3) == at(l-2) {
			y = pre(l - 3)
		}
		if y != nil {
			usage = Sym("PAST")
		}
	case suf(l-3) == "ING":
		y = pre(l-3, "E")
		if y == nil {
			y = pre(l - 3)
		}
		if y == nil && at(l-3) == "Y" {
			y = pre(l-4, "IE")
		}
		if y == nil && at(l-4) == at(l-3) {
			y = pre(l - 4)
		}
		if y != nil {
			usage = Sym("PROGRESSIVE")
		}
	}
	if y != nil {
		return list(y, usage)
	}
	return list(v, Sym("ROOT"))
}

// ---- PRON.MLI ----

func (p *Parser) matchpp(pron, def Value) Value {
	if p.depth > maxDepth {
		return nil
	}
	pronatt := p.getatt(pron)
	if isPP(def) && matchatt(pronatt, p.getatt(nth(def, 2))) {
		return nth(def, 2)
	}
	var r1, slot Value
	r2 := false
	for _, s := range slice(cdr(def)) {
		slot = s
		if consp(slot) && !(p.Fix && equal(car(slot), Sym("REQUIRE"))) {
			if consp(nth(slot, 2)) {
				p.depth++
				r1 = p.matchpp(pron, nth(slot, 2))
				p.depth--
			} else if !variable(nth(slot, 2)) && !(p.Fix && firstChar(nth(slot, 2)) == "$") {
				r2 = matchatt(pronatt, p.getatt(nth(slot, 2)))
			}
		}
		if r1 != nil || r2 {
			break
		}
	}
	if r1 != nil {
		return r1
	}
	if r2 {
		return nth(slot, 2)
	}
	return nil
}

func (p *Parser) getatt(pp Value) Value { return p.get(pp, "ATTRIBUTES") }

func matchatt(pron, pp Value) bool {
	for ; pron != nil; pron = cdr(pron) {
		if !equal(findatt(pp, nth(car(pron), 1)), nth(car(pron), 2)) {
			return false
		}
	}
	return true
}

func findatt(attlist, att Value) Value {
	for ; attlist != nil; attlist = cdr(attlist) {
		if equal(nth(car(attlist), 1), att) {
			return nth(car(attlist), 2)
		}
	}
	return nil
}

// ---- GEN.MLI ----

// summary prints a summary of the whole list
func (p *Parser) summary(cdlist Value) {
	p.nl()
	p.w("Summary:\n")
	for _, stack := range slice(cdlist) {
		p.w("----------")
		for _, lang := range p.LangList {
			p.w("------\n")
			if lang == "CD" {
				p.printstack(reverse(stack), 1)
				p.nl()
			} else {
				for _, cd := range slice(reverse(stack)) {
					p.gen(cd, lang)
					p.nl()
				}
			}
		}
	}
}

// gen generates pseudo language from a conceptualization
func (p *Parser) gen(cd Value, lang Sym) {
	outline := getlang(cd, lang) // find the language framework
	for _, item := range slice(outline) {
		if s, ok := item.(Str); ok {
			p.w(" " + string(s))
			continue
		}
		var x, lastSlot Value
		if atom(item) {
			x = findrole(item, cd)
			lastSlot = item
		} else { // i.e. (OBJECT ACTOR)
			x = cd
			for _, slot := range slice(item) {
				x = findrole(slot, x)
				lastSlot = slot
			}
		}
		switch {
		case atom(x):
			if p.Fix && (variable(x) || firstChar(x) == "$") {
				p.w(" " + placeholder(lastSlot, lang))
			} else if variable(x) || firstChar(x) == "$" || x == nil {
				p.w(" " + princ(x))
			} else {
				p.printword(lang, x)
			}
		case atom(nth(x, 2)) && nth(x, 2) != nil: // noun group
			for _, i := range slice(x) {
				p.printword(lang, i)
			}
		default:
			p.gen(x, lang)
		}
	}
}

func getlang(cd Value, lang Sym) Value {
	for _, slot := range slice(cdr(cd)) {
		if consp(slot) && equal(car(slot), lang) {
			return nth(slot, 2)
		}
	}
	return nil
}

func (p *Parser) printword(lang Sym, word Value) {
	p.w(" " + princ(findatt(p.getatt(word), lang)))
}

// ---- pretty printer (SPRINT) ----

const lineWidth = 79

func (p *Parser) sprint(x Value, col int) {
	p.tab(col)
	p.pp(x)
}

func (p *Parser) pp(x Value) {
	flat := prin1(x)
	if atom(x) || p.col+len(flat) <= lineWidth {
		p.w(flat)
		return
	}
	p.w("(" + prin1(car(x)))
	rest := slice(cdr(x))
	if len(rest) > 0 {
		p.w(" ")
		argcol := p.col
		for i, e := range rest {
			if i > 0 {
				p.nl()
				p.tab(argcol)
			}
			p.pp(e)
		}
	}
	p.w(")")
}

var _ = fmt.Sprint
