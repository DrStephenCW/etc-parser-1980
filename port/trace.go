package main

// Trace records what ETC does, word by word, for the web page.

import "strings"

type Trace struct {
	Steps  []Step   `json:"steps"`
	Final  []Scored `json:"final"`
	Output string   `json:"output"`
}

type Step struct {
	Word   string     `json:"word"`
	Root   string     `json:"root,omitempty"`
	Usage  string     `json:"usage,omitempty"`
	Senses []string   `json:"senses"`
	Rules  []Rule     `json:"rules"`
	Note   string     `json:"note,omitempty"`
	Stacks [][]string `json:"stacks"`
	Skip   bool       `json:"skip"`
}

type Rule struct {
	Name string `json:"name"`
	Text string `json:"text"`
}

type Scored struct {
	Stack []string `json:"stack"`
	Score int      `json:"score"`
	Best  bool     `json:"best"`
}

func head(cd Value) string { return princ(car(cd)) }

func (p *Parser) cdString(cd Value) string {
	var b strings.Builder
	q := &Parser{out: &b}
	q.pp2(p.striplang(cd), 58)
	return b.String()
}

// pp2 is the SPRINT layout with a narrower right margin.
func (p *Parser) pp2(x Value, width int) {
	flat := prin1(x)
	if atom(x) || p.col+len(flat) <= width {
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
			p.pp2(e, width)
		}
	}
	p.w(")")
}

func (p *Parser) traceWord(word0 Sym, root, usage, def Value) {
	if p.Trace == nil {
		return
	}
	st := Step{Word: string(word0), Senses: []string{}, Rules: []Rule{}, Stacks: [][]string{}}
	if !equal(root, word0) {
		st.Root = princ(root)
	}
	if !equal(usage, Sym("ROOT")) {
		st.Usage = princ(usage)
	}
	for _, d := range slice(def) {
		st.Senses = append(st.Senses, p.cdString(d))
	}
	st.Skip = def == nil
	p.Trace.Steps = append(p.Trace.Steps, st)
}

func (p *Parser) cur() *Step {
	if p.Trace == nil || len(p.Trace.Steps) == 0 {
		return nil
	}
	return &p.Trace.Steps[len(p.Trace.Steps)-1]
}

func (p *Parser) traceRule(name, text string) {
	if s := p.cur(); s != nil {
		for _, r := range s.Rules {
			if r.Name == name && r.Text == text {
				return
			}
		}
		s.Rules = append(s.Rules, Rule{name, text})
	}
}

func (p *Parser) traceNote(text string) {
	if s := p.cur(); s != nil {
		s.Note = text
	}
}

func (p *Parser) stackStrings(stack Value) []string {
	r := []string{}
	for _, cd := range slice(stack) {
		r = append(r, p.cdString(cd))
	}
	return r
}

func (p *Parser) traceStacks(cdlist Value) {
	if s := p.cur(); s != nil {
		s.Stacks = [][]string{}
		for _, st := range slice(cdlist) {
			s.Stacks = append(s.Stacks, p.stackStrings(st))
		}
	}
}

func (p *Parser) traceFinal(cdlist Value) {
	if p.Trace == nil {
		return
	}
	best := p.best(cdlist)
	p.Trace.Final = []Scored{}
	for _, st := range slice(cdlist) {
		n := count(st)
		if p.Fix {
			p0 = p
			n = fixCount(st)
		}
		p.Trace.Final = append(p.Trace.Final, Scored{p.stackStrings(st), n, memq(st, best)})
	}
}

// WordInfo describes one dictionary word for the word panel.
type WordInfo struct {
	Word    string   `json:"word"`
	Kind    string   `json:"kind"`
	English string   `json:"english,omitempty"`
	French  string   `json:"french,omitempty"`
	Gender  string   `json:"gender,omitempty"`
	Root    string   `json:"root,omitempty"`
	Senses  []string `json:"senses"`
	New     bool     `json:"new"`
}

func (p *Parser) Words(old map[Sym]bool) []WordInfo {
	var r []WordInfo
	for _, w := range p.Vocabulary() {
		s := Sym(w)
		wi := WordInfo{Word: w, Senses: []string{}, New: !old[s]}
		def := p.getd(s)
		if irr := p.get(s, "IRREG"); irr != nil {
			wi.Root = princ(nth(irr, 1)) + " (" + strings.ToLower(princ(nth(irr, 2))) + ")"
			if def == nil {
				def = p.getd(nth(irr, 1))
			}
		}
		for _, d := range slice(def) {
			wi.Senses = append(wi.Senses, p.cdString(d))
		}
		att := p.getatt(s)
		if e := findatt(att, Sym("ENGLISH")); e != nil {
			wi.English = princ(e)
		}
		if f := findatt(att, Sym("FRENCH")); f != nil {
			wi.French = princ(f)
		}
		if g := findatt(att, Sym("GENDER")); g != nil {
			wi.Gender = strings.ToLower(princ(g))
		}
		wi.Kind = kindOf(def)
		r = append(r, wi)
	}
	return r
}

func kindOf(def Value) string {
	kind := ""
	for _, d := range slice(def) {
		k := "verb"
		switch {
		case isPP(d) && variable(nth(d, 2)):
			k = "pronoun"
		case isPP(d):
			k = "noun"
		case isPrep(d):
			k = "preposition"
		case isDo(d):
			continue
		}
		if kind == "" {
			kind = k
		} else if kind != k && !strings.Contains(kind, k) {
			kind += "/" + k
		}
	}
	if kind == "" {
		kind = "verb"
	}
	return kind
}
