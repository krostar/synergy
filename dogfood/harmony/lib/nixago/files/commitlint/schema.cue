import "list"

@jsonschema(schema="http://json-schema.org/draft-07/schema#")
@jsonschema(id="https://json.schemastore.org/commitlintrc.json")
$schema?: string

// Resolvable ids to commitlint configurations to extend
extends?: matchN(1, [[...string], string])

// Resolvable id to conventional-changelog parser preset to import and use
parserPreset?: matchN(1, [
	string,
	close({
		name?:         string
		path?:         string
		parserOpts?:   _
		parser?:       _
		presetConfig?: _
	}),
])

// Custom URL to show upon failure
helpUrl?: string

// Resolvable id to package, from node_modules, which formats the output
formatter?: string

// Rules to check against
rules?: {...} & {[string]: #rule}

// Resolvable ids or inline plugin objects for commitlint plugins
plugins?: [...matchN(1, [
	string,
	{
		rules!: {...}
		...
	},
])]

// Additional commits to ignore, defined by ignore matchers
ignores?: [..._]

// Whether commitlint uses the default ignore rules
defaultIgnores?: bool

// Interactive prompt configuration used by @commitlint/prompt and @commitlint/cz-commitlint
prompt?: {
	settings?: {
		scopeEnumSeparator?:   string
		enableMultipleScopes?: bool
		useExclamationMark?:   bool
		...
	}
	messages?: [string]: string
	questions?: [string]: {
		description?: string
		messages?: [string]: string
		enum?: [string]: {
			description?: string
			title?:       string
			emoji?:       string
			...
		}
		emojiInHeader?: bool
		...
	}
	...
}

#rule: matchN(>=1, [
	list.MaxItems(1) & [==0 | ==1 | ==2],
	list.MaxItems(2) & [==0 | ==1 | ==2, "always" | "never"],
	list.MaxItems(3) & [==0 | ==1 | ==2, "always" | "never", _],
])
...
