package main

import (
	"bufio"
	_ "embed"
	"flag"
	"fmt"
	"io"
	"os"
	"strconv"
	"strings"
)

//go:embed DEF.LSP
var defLSP string

//go:embed MORE.LSP
var moreLSP string

const banner = `---------------------------------------------------------------
|                     EEEEE TTTTT  CCCC                         |
|                     E       T   C                             |
|                     EEE     T   C                             |
|                     E       T   C                             |
|                     EEEEE   T    CCCC O                       |
|                                                               |
|                     English To   Cd                           |
|                                                               |
|                            By                                 |
|                     Stephen Whitehill                         |
|                            and                                |
|                      Stephen Willson                          |
|                                                               |
|                     Copyright (c) 1980                        |
 ---------------------------------------------------------------
`

func main() {
	fix := flag.Bool("fix", false, "repair the two list-structure slips in the March 1980 code")
	gabby := flag.Int("gabby", 0, "debugging output: 0, 1 (stacks per word) or 2 (every integration)")
	echo := flag.Bool("e", false, "echo each input line (for replaying a file)")
	defs := flag.String("defs", "", "read word definitions from this file instead of the built-in 1980 DEF.LSP")
	quiet := flag.Bool("q", false, "no banner")
	more := flag.String("more", "auto", "load the 2026 word file MORE.LSP: auto (with -fix), true or false")
	flag.Parse()

	src := defLSP
	if *defs != "" {
		b, err := os.ReadFile(*defs)
		if err != nil {
			fmt.Fprintln(os.Stderr, err)
			os.Exit(1)
		}
		src = string(b)
	}
	p, err := NewParser(src, os.Stdout)
	if err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
	p.Fix = *fix
	if *more == "true" || (*more == "auto" && *fix) {
		p.Load(moreLSP)
	}
	p.Gabby = *gabby
	if !*quiet {
		fmt.Print(banner)
		fmt.Println("Type a sentence after the ! prompt. A number sets GABBY (debug level).")
		fmt.Println("! repeats the last sentence. HELP lists the words it knows. Quit with Ctrl-D.")
	}
	Top(p, os.Stdin, os.Stdout, *echo)
}

// Top is the loop which reads and parses sentences.
func Top(p *Parser, in io.Reader, out io.Writer, echo bool) {
	sc := bufio.NewScanner(in)
	var lastsent []Sym
	for {
		fmt.Fprint(out, "\n!")
		p.col = 1
		if !sc.Scan() {
			fmt.Fprintln(out)
			return
		}
		line := sc.Text()
		if echo {
			fmt.Fprintln(out, line)
		}
		p.col = 0
		sentence := words(line)
		if len(sentence) == 0 {
			continue
		}
		if strings.HasPrefix(strings.TrimSpace(line), "(") {
			fmt.Fprintln(out, "(In 1980 a list typed here was EVALed as Lisp. Not in this port.)")
			continue
		}
		if n, err := strconv.Atoi(string(sentence[0])); err == nil {
			p.Gabby = n // set amount of debugging info printed
			continue
		}
		if len(sentence) == 1 && sentence[0] == "HELP" {
			fmt.Fprintln(out, "Words:", strings.Join(p.Vocabulary(), " "))
			continue
		}
		if len(sentence) == 1 && sentence[0] == "!" {
			sentence = lastsent // the last sentence (great for debugging)
			fmt.Fprintln(out, symsString(sentence))
		} else {
			lastsent = sentence
		}
		p.ETC(sentence)
	}
}

func words(line string) []Sym {
	var r []Sym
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
