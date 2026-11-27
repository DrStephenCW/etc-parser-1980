package main

import (
	"sort"
	"strings"
)

func sortStrings(s []string) { sort.Strings(s) }

func words(line string) []Sym {
	var r []Sym
	line = strings.ReplaceAll(line, "\u2019", "'")
	f := strings.FieldsFunc(strings.ToUpper(line), func(c rune) bool {
		return c == ' ' || c == '\t' || c == ',' || c == '.' || c == '?' || c == ';' || c == ':'
	})
	for _, w := range f {
		r = append(r, Sym(w))
	}
	return r
}

func symsString(s []Sym) string {
	var b []string
	for _, x := range s {
		b = append(b, string(x))
	}
	return "(" + strings.Join(b, " ") + ")"
}

// Vocabulary lists the words that have definitions or irregular forms.
func (p *Parser) Vocabulary() []string {
	var r []string
	for s, m := range p.props {
		if m["DEFINITION"] != nil || m["IRREG"] != nil {
			r = append(r, string(s))
		}
	}
	sortStrings(r)
	return r
}
