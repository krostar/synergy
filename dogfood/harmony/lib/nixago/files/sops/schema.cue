creation_rules?:    [..._#creationRule]
destination_rules?: [..._#destinationRule]
stores?: {
	dotenv?:      {}
	ini?:         {}
	json_binary?: {indent?: int}
	json?:        {indent?: int}
	yaml?:        {indent?: int}
}

// either a comma-separated string or a list of strings
_#keys: string | [...string]

_#creationRule: {
	age?:                       _#keys
	aws_profile?:               string
	azure_keyvault?:            _#keys
	encrypted_comment_regex?:   string
	encrypted_regex?:           string
	encrypted_suffix?:          string
	gcp_kms?:                   _#keys
	hc_vault_transit_uri?:      _#keys
	hckms?:                     [...string]
	key_groups?:                [..._#keyGroup]
	kms?:                       _#keys
	mac_only_encrypted?:        bool
	path_regex?:                string
	pgp?:                       _#keys
	shamir_threshold?:          int
	unencrypted_comment_regex?: string
	unencrypted_regex?:         string
	unencrypted_suffix?:        string
}

_#destinationRule: {
	gcs_bucket?:          string
	gcs_prefix?:          string
	omit_extensions?:     bool
	path_regex?:          string
	recreation_rule?:     _#creationRule
	s3_bucket?:           string
	s3_prefix?:           string
	vault_address?:       string
	vault_kv_mount_name?: string
	vault_kv_version?:    int
	vault_path?:          string
}

_#keyGroup: {
	age?:            [...string]
	azure_keyvault?: [..._#azureKVKey]
	gcp_kms?:        [..._#gcpKmsKey]
	hc_vault?:       [...string]
	hckms?:          [..._#hckmsKey]
	kms?:            [..._#kmsKey]
	merge?:          [..._#keyGroup]
	pgp?:            [...string]
}

_#kmsKey: {
	arn:          string
	aws_profile?: string
	context?:     {[string]: null | string}
	role?:        string
}

_#gcpKmsKey: {
	resource_id: string
}

_#hckmsKey: {
	key_id: string
}

_#azureKVKey: {
	key:      string
	vaultUrl: string
	version?: string
}
