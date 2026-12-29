package main

import (
	"encoding/json"
	"fmt"
	"strings"
	"unicode/utf8"

	"github.com/alecthomas/kong"
)

type Stats struct {
	Bytes      int `json:"bytes"`
	CodePoints int `json:"code_points"`
	Words      int `json:"words"`
}
type BytesCmd struct {
	Text string `arg:"" help:"Text to measure"`
}

func (c *BytesCmd) Run() error { fmt.Println(len(c.Text)); return nil }

type WordsCmd struct {
	Text string `arg:"" help:"Text to measure"`
}

func (c *WordsCmd) Run() error { fmt.Println(len(strings.Fields(c.Text))); return nil }

type StatsCmd struct {
	Format string `short:"f" enum:"text,json" default:"text" help:"Output format"`
	Text   string `arg:"" help:"Text to measure"`
}

func (c *StatsCmd) Run() error {
	s := Stats{len(c.Text), utf8.RuneCountInString(c.Text), len(strings.Fields(c.Text))}
	if c.Format == "json" {
		b, _ := json.Marshal(s)
		fmt.Println(string(b))
	} else {
		fmt.Printf("Bytes: %d\nCode points: %d\nWords: %d\n", s.Bytes, s.CodePoints, s.Words)
	}
	return nil
}

var CLI struct {
	Version kong.VersionFlag
	Bytes   BytesCmd `cmd:"" help:"Count UTF-8 bytes."`
	Words   WordsCmd `cmd:"" help:"Count words separated by whitespace."`
	Stats   StatsCmd `cmd:"" help:"Show bytes, code points, and words together."`
}

func main() {
	ctx := kong.Parse(&CLI, kong.Name("textsize"), kong.Description("Measure text."), kong.Vars{"version": "0.1.0"})
	ctx.FatalIfErrorf(ctx.Run())
}
