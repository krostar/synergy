// Mirrors git-cliff-core/src/config.rs (git-cliff 2.14.2).

// TextProcessor: used by changelog.postprocessors and git.commit_preprocessors.
#TextProcessor: {pattern: string, replace?: string, replace_command?: string}
#LinkParser: {pattern: string, href: string, text?: string}
#CommitParser: {
	sha?:           string
	message?:       string
	body?:          string
	footer?:        string
	group?:         string
	default_scope?: string
	scope?:         string
	skip?:          bool
	continue?:      bool
	field?:         string
	pattern?:       string
}
#ProcessingStep: "commit_preprocessors" | "split_commits" | "conventional_commits" | "commit_parsers" | "link_parsers"
#Remote: {
	owner:         string
	repo:          string
	token?:        string
	api_url?:      string
	http_timeout?: string
	native_tls?:   bool
}

changelog?: {
	header?:        string
	header_marker?: string
	body?:          string
	footer?:        string
	trim?:          bool
	render_always?: bool
	format?:        bool
	postprocessors?: [...#TextProcessor]
	output?: string
}

git?: {
	processing_order?: [...#ProcessingStep]
	conventional_commits?:  bool
	require_conventional?:  bool
	filter_unconventional?: bool
	split_commits?:         bool
	commit_preprocessors?: [...#TextProcessor]
	commit_parsers?: [...#CommitParser]
	protect_breaking_commits?: bool
	link_parsers?: [...#LinkParser]
	filter_commits?:           bool
	fail_on_unmatched_commit?: bool
	tag_pattern?:              string
	skip_tags?:                string
	ignore_tags?:              string
	count_tags?:               string
	limit_tags?:               int & >=0
	use_branch_tags?:          bool
	topo_order?:               bool
	topo_order_commits?:       bool
	sort_commits?:             "newest" | "oldest"
	limit_commits?:            int & >=0
	recurse_submodules?:       bool
	include_paths?: [...string]
	exclude_paths?: [...string]
}

remote?: {
	offline?:      bool
	github?:       #Remote
	gitlab?:       #Remote
	gitea?:        #Remote
	bitbucket?:    #Remote
	azure_devops?: #Remote
}

bump?: {
	features_always_bump_minor?:   bool
	breaking_always_bump_major?:   bool
	initial_tag?:                  string
	custom_major_increment_regex?: string
	custom_minor_increment_regex?: string
	no_increment_regex?:           string
	bump_type?:                    "major" | "minor" | "patch"
}
