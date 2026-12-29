package main

import (
	"encoding/json"
	"fmt"
	"os"
	"strings"
	"unicode/utf8"

	"github.com/spf13/cobra"
)

type Stats struct {
	Bytes      int `json:"bytes"`
	CodePoints int `json:"code_points"`
	Words      int `json:"words"`
}

func main() {
	root := &cobra.Command{Use: "textsize", Short: "Measure text.", Version: "0.1.0"}
	root.AddCommand(&cobra.Command{Use: "bytes TEXT", Short: "Count UTF-8 bytes.", Args: cobra.ExactArgs(1),
		Run: func(_ *cobra.Command, a []string) { fmt.Println(len(a[0])) }})
	root.AddCommand(&cobra.Command{Use: "words TEXT", Short: "Count words separated by whitespace.", Args: cobra.ExactArgs(1),
		Run: func(_ *cobra.Command, a []string) { fmt.Println(len(strings.Fields(a[0]))) }})
	var format string
	stats := &cobra.Command{Use: "stats TEXT", Short: "Show bytes, code points, and words together.", Args: cobra.ExactArgs(1),
		RunE: func(_ *cobra.Command, a []string) error {
			s := Stats{len(a[0]), utf8.RuneCountInString(a[0]), len(strings.Fields(a[0]))}
			switch format {
			case "json":
				b, _ := json.Marshal(s)
				fmt.Println(string(b))
			case "text":
				fmt.Printf("Bytes: %d\nCode points: %d\nWords: %d\n", s.Bytes, s.CodePoints, s.Words)
			default:
				return fmt.Errorf("invalid format %q", format)
			}
			return nil
		}}
	stats.Flags().StringVarP(&format, "format", "f", "text", "Output format")
	stats.RegisterFlagCompletionFunc("format", cobra.FixedCompletions([]string{"text", "json"}, cobra.ShellCompDirectiveNoFileComp))
	root.AddCommand(stats)
	if root.Execute() != nil {
		os.Exit(2)
	}
}
