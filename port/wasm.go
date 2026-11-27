//go:build js && wasm

package main

// The web version: the same parser compiled to WebAssembly. It exports
// etcParse(sentence, fix) and etcWords(fix), which return JSON for
// site/index.html to draw.

import (
	"bytes"
	"encoding/json"
	"syscall/js"
)

func newParser(fix bool, out *bytes.Buffer) *Parser {
	p, _ := NewParser(defLSP, out)
	p.Fix = fix
	if fix {
		p.Load(moreLSP)
	}
	return p
}

func main() {
	js.Global().Set("etcParse", js.FuncOf(func(this js.Value, args []js.Value) any {
		var out bytes.Buffer
		p := newParser(args[1].Bool(), &out)
		p.Trace = &Trace{}
		p.ETC(words(args[0].String()))
		p.Trace.Output = out.String()
		b, _ := json.Marshal(p.Trace)
		return string(b)
	}))
	js.Global().Set("etcWords", js.FuncOf(func(this js.Value, args []js.Value) any {
		var out bytes.Buffer
		old := map[Sym]bool{}
		for s, m := range newParser(false, &out).props {
			if m["DEFINITION"] != nil || m["IRREG"] != nil {
				old[s] = true
			}
		}
		b, _ := json.Marshal(newParser(args[0].Bool(), &out).Words(old))
		return string(b)
	}))
	select {}
}
