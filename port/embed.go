package main

import _ "embed"

//go:embed DEF.LSP
var defLSP string // the 1980 dictionary, as found

//go:embed MORE.LSP
var moreLSP string // the 2026 additions
