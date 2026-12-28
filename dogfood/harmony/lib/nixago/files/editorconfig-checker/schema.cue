{
	Version?:         string
	Verbose?:         bool
	Format?:          "default" | "codeclimate" | "gcc" | "github-actions"
	Debug?:           bool
	IgnoreDefaults?:  bool
	SpacesAfterTabs?: bool
	NoColor?:         bool
	Exclude?: [...string]
	AllowedContentTypes?: [...string]
	PassedFiles?: [...string]
	Disable?: {
		Charset?:                bool
		EndOfLine?:              bool
		Indentation?:            bool
		IndentSize?:             bool
		InsertFinalNewline?:     bool
		TrimTrailingWhitespace?: bool
		MaxLineLength?:          bool
	}
}
