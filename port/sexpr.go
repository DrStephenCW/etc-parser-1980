package main

// S-expressions, a reader for the 1980 UCI LISP data file (DEF.LSP),
// and the list functions ETC uses.

import (
	"fmt"
	"strconv"
	"strings"
)

// Value is a Lisp object: nil (NIL), Sym, Num, Str or *Cell.
type Value interface{}

type Sym string
type Num int
type Str string

type Cell struct {
	Car, Cdr Value
}

var T = Sym("T")

func cons(a, b Value) Value { return &Cell{a, b} }

func list(xs ...Value) Value {
	var r Value
	for i := len(xs) - 1; i >= 0; i-- {
		r = cons(xs[i], r)
	}
	return r
}

func consp(x Value) bool { _, ok := x.(*Cell); return ok }
func atom(x Value) bool  { return !consp(x) }
func numberp(x Value) bool {
	_, ok := x.(Num)
	return ok
}

// car and cdr of an atom give NIL here. (In UCI LISP the CDR of an atom
// was its property list; no well-behaved path in ETC depends on that.)
func car(x Value) Value {
	if c, ok := x.(*Cell); ok {
		return c.Car
	}
	return nil
}
func cdr(x Value) Value {
	if c, ok := x.(*Cell); ok {
		return c.Cdr
	}
	return nil
}
func cddr(x Value) Value  { return cdr(cdr(x)) }
func cdddr(x Value) Value { return cdr(cdr(cdr(x))) }

// nth is MLISP's X[n], 1-based.
func nth(x Value, n int) Value {
	if n < 1 {
		return nil
	}
	for i := 1; i < n; i++ {
		x = cdr(x)
	}
	return car(x)
}

func slice(x Value) []Value {
	var r []Value
	for ; consp(x); x = cdr(x) {
		r = append(r, car(x))
	}
	return r
}

func length(x Value) int { return len(slice(x)) }

func equal(a, b Value) bool {
	switch av := a.(type) {
	case nil:
		return b == nil
	case *Cell:
		bv, ok := b.(*Cell)
		return ok && equal(av.Car, bv.Car) && equal(av.Cdr, bv.Cdr)
	default:
		return a == b
	}
}

// appendL is APPEND (the MLISP @ operator).
func appendL(a, b Value) Value {
	xs := slice(a)
	r := b
	for i := len(xs) - 1; i >= 0; i-- {
		r = cons(xs[i], r)
	}
	return r
}

func reverse(x Value) Value {
	var r Value
	for ; consp(x); x = cdr(x) {
		r = cons(car(x), r)
	}
	return r
}

// subst is SUBST(new, old, tree).
func subst(nw, old, tree Value) Value {
	if equal(tree, old) {
		return nw
	}
	if c, ok := tree.(*Cell); ok {
		return cons(subst(nw, old, c.Car), subst(nw, old, c.Cdr))
	}
	return tree
}

// inp is the INP operator: is x anywhere inside tree?
func inp(x, tree Value) bool {
	if equal(x, tree) {
		return true
	}
	if c, ok := tree.(*Cell); ok {
		return inp(x, c.Car) || inp(x, c.Cdr)
	}
	return false
}

func flatten(x Value) []Value {
	switch v := x.(type) {
	case nil:
		return nil
	case *Cell:
		var r []Value
		for ; consp(x); x = cdr(x) {
			r = append(r, flatten(car(x))...)
		}
		if x != nil {
			r = append(r, x)
		}
		_ = v
		return r
	default:
		return []Value{x}
	}
}

func memq(x, l Value) bool {
	for ; consp(l); l = cdr(l) {
		if equal(x, car(l)) {
			return true
		}
	}
	return false
}

func assoc(key, l Value) Value {
	for ; consp(l); l = cdr(l) {
		e := car(l)
		if consp(e) && equal(car(e), key) {
			return e
		}
	}
	return nil
}

// firstChar is CAR(EXPLODE(X)).
func firstChar(x Value) string {
	s := princ(x)
	if s == "" {
		return ""
	}
	return s[:1]
}

func prin1(x Value) string {
	var b strings.Builder
	writeValue(&b, x, true)
	return b.String()
}

func princ(x Value) string {
	var b strings.Builder
	writeValue(&b, x, false)
	return b.String()
}

func writeValue(b *strings.Builder, x Value, quote bool) {
	switch v := x.(type) {
	case nil:
		b.WriteString("NIL")
	case Sym:
		b.WriteString(string(v))
	case Num:
		b.WriteString(strconv.Itoa(int(v)))
	case Str:
		if quote {
			b.WriteString("\"" + string(v) + "\"")
		} else {
			b.WriteString(string(v))
		}
	case *Cell:
		b.WriteByte('(')
		first := true
		for ; consp(x); x = cdr(x) {
			if !first {
				b.WriteByte(' ')
			}
			first = false
			writeValue(b, car(x), quote)
		}
		if x != nil {
			b.WriteString(" . ")
			writeValue(b, x, quote)
		}
		b.WriteByte(')')
	default:
		fmt.Fprint(b, v)
	}
}

// ---- reader ----

// readAll reads every top-level form of a UCI LISP source text.
// ~ starts a comment that runs to the end of the line. [ and ] are
// super-brackets: ] closes every ( back to the matching [, or every open
// paren if there is no [. A stray ) at top level is skipped.
func readAll(src string) ([]Value, error) {
	toks := tokenize(src)
	var forms []Value
	type frame struct {
		items   []Value
		bracket bool
	}
	var stack []*frame
	closeTop := func() Value {
		f := stack[len(stack)-1]
		stack = stack[:len(stack)-1]
		return list(f.items...)
	}
	emit := func(v Value) {
		if len(stack) == 0 {
			forms = append(forms, v)
		} else {
			f := stack[len(stack)-1]
			f.items = append(f.items, v)
		}
	}
	for _, t := range toks {
		switch t {
		case "(":
			stack = append(stack, &frame{})
		case "[":
			stack = append(stack, &frame{bracket: true})
		case ")":
			if len(stack) == 0 {
				continue
			}
			emit2 := closeTop()
			emit(emit2)
		case "]":
			// find the innermost [
			k := -1
			for i := len(stack) - 1; i >= 0; i-- {
				if stack[i].bracket {
					k = i
					break
				}
			}
			if k < 0 {
				k = 0
			}
			for len(stack) > k {
				v := closeTop()
				emit(v)
			}
		default:
			emit(atomFromToken(t))
		}
	}
	for len(stack) > 0 {
		v := closeTop()
		emit(v)
	}
	return forms, nil
}

func tokenize(src string) []string {
	var toks []string
	r := []rune(src)
	for i := 0; i < len(r); i++ {
		c := r[i]
		switch {
		case c == '~':
			for i < len(r) && r[i] != '\n' {
				i++
			}
		case c == ' ' || c == '\t' || c == '\n' || c == '\r' || c == '\f':
		case c == '(' || c == ')' || c == '[' || c == ']':
			toks = append(toks, string(c))
		case c == '"':
			j := i + 1
			for j < len(r) && r[j] != '"' {
				j++
			}
			toks = append(toks, string(r[i:min(j+1, len(r))]))
			i = j
		default:
			j := i
			for j < len(r) && !strings.ContainsRune(" \t\n\r\f()[]\"~", r[j]) {
				j++
			}
			toks = append(toks, string(r[i:j]))
			i = j - 1
		}
	}
	return toks
}

func atomFromToken(t string) Value {
	if strings.HasPrefix(t, "\"") {
		return Str(strings.Trim(t, "\""))
	}
	if n, err := strconv.Atoi(t); err == nil {
		return Num(n)
	}
	if strings.EqualFold(t, "NIL") {
		return nil
	}
	return Sym(strings.ToUpper(t))
}
