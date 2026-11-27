package main

import (
	"bytes"
	"encoding/json"
	"strings"
	"testing"
)

func TestTrace(t *testing.T) {
	var out bytes.Buffer
	p, _ := NewParser(defLSP, &out)
	p.Fix = true
	p.Load(moreLSP)
	p.Trace = &Trace{}
	p.ETC(words("JOHN GAVE MARY A KISS AND SHE ATE IT"))
	b, _ := json.MarshalIndent(p.Trace, "", " ")
	if len(p.Trace.Steps) != 9 || !strings.Contains(string(b), "pronoun") {
		t.Errorf("trace:\n%s", b)
	}
	t.Log(string(b)[:3000])
	ws := p.Words(map[Sym]bool{})
	if len(ws) < 400 {
		t.Errorf("only %d words", len(ws))
	}
}
