variable "org_name" {
  type        = string
  description = "The name of the Meraki organization to create"
  default     = "HLV Technologies LLC"
}

variable "org_management_details" {
  type = list(object({
    name  = string
    value = string
  }))
  default = []
}

variable "admins" {
  type = map(object({
    name                  = string
    org_access            = optional(string, "full")
    authentication_method = optional(string, "Email")
    networks = optional(list(object({
      id     = string
      access = string
    })), [])
    tags = optional(list(object({
      tag    = string
      access = string
    })), [])
  }))
  description = "Dashboard administrators keyed by email"
  default     = {}
}

variable "saml_roles" {
  type = map(object({
    org_access = string
    networks = optional(list(object({
      id     = string
      access = string
    })), [])
    tags = optional(list(object({
      tag    = string
      access = string
    })), [])
  }))
  description = "SAML roles keyed by role name"
  default     = {}
}

variable "login_security" {
  type = object({
    enforce_password_expiration       = optional(bool, false)
    password_expiration_days          = optional(number)
    enforce_different_passwords       = optional(bool, false)
    num_different_passwords           = optional(number)
    enforce_strong_passwords          = optional(bool, true)
    minimum_password_length           = optional(number)
    enforce_account_lockout           = optional(bool, false)
    account_lockout_attempts          = optional(number)
    enforce_idle_timeout              = optional(bool, false)
    idle_timeout_minutes              = optional(number)
    enforce_two_factor_auth           = optional(bool, false)
    enforce_login_ip_ranges           = optional(bool, false)
    login_ip_ranges                   = optional(list(string), [])
    api_key_ip_restrictions_enabled   = optional(bool, false)
    api_key_ip_restrictions_ip_ranges = optional(list(string), [])
  })
  description = "Organization login security settings; null leaves them unmanaged"
  default     = null
}

variable "snmp" {
  type = object({
    v2c_enabled = optional(bool, false)
    v3_enabled  = optional(bool, false)
    peer_ips    = optional(list(string), [])
  })
  description = "Organization SNMP settings (v3 credentials are not managed); null leaves them unmanaged"
  default     = null
}

variable "policy_objects" {
  type = map(object({
    category  = optional(string, "network")
    type      = string
    cidr      = optional(string)
    fqdn      = optional(string)
    ip        = optional(string)
    mask      = optional(string)
    group_ids = optional(list(string), [])
  }))
  description = "Policy objects keyed by name"
  default     = {}
}

variable "vpn_firewall_rules" {
  type = object({
    syslog_default_rule = optional(bool) # not returned by the API; leave null unless you need to set it
    rules = list(object({
      comment        = optional(string)
      policy         = string
      protocol       = optional(string, "any")
      src_cidr       = optional(string, "Any")
      src_port       = optional(string, "Any")
      dest_cidr      = optional(string, "Any")
      dest_port      = optional(string, "Any")
      syslog_enabled = optional(bool, false)
    }))
  })
  description = "Organization site-to-site VPN firewall rules (excluding the default rule); null leaves them unmanaged"
  default     = null
}

variable "third_party_vpn_peers" {
  type = list(object({
    name                  = string
    private_subnets       = list(string)
    peer_id               = optional(string) # existing peers: keep the dashboard ID so updates don't recreate the peer
    public_ip             = optional(string)
    public_hostname       = optional(string)
    remote_id             = optional(string)
    local_id              = optional(string)
    ike_version           = optional(string, "2")
    network_tags          = optional(list(string), ["all"])
    network_ids           = optional(list(string))
    is_route_based        = optional(bool, false)
    ipsec_policies_preset = optional(string, "default") # ignored when ipsec_policies is set
    ipsec_policies = optional(object({                  # custom policies instead of a preset
      ike_cipher_algo          = list(string)
      ike_auth_algo            = list(string)
      ike_prf_algo             = optional(list(string), ["default"])
      ike_diffie_hellman_group = list(string)
      ike_lifetime             = optional(number, 28800)
      child_cipher_algo        = list(string)
      child_auth_algo          = list(string)
      child_pfs_group          = list(string)
      child_lifetime           = optional(number, 3600)
    }))
    priority_in_group                 = optional(number)
    group_number                      = optional(number)
    group_failover_direct_to_internet = optional(bool)
    group_active_active_tunnel        = optional(bool)
    secret_version                    = number # change to push a new secret (e.g. derived from the secret store's version)
  }))
  description = "Organization third-party (non-Meraki) site-to-site VPN peers, in API order; null leaves them unmanaged. Secrets go in third_party_vpn_peer_secrets."
  default     = null

  # MX 27.1 drops these for new or modified peers; refuse them in custom policies.
  validation {
    condition = alltrue([
      for p in coalesce(var.third_party_vpn_peers, []) : p.ipsec_policies == null || length(setintersection(
        toset(flatten([
          p.ipsec_policies.ike_cipher_algo, p.ipsec_policies.ike_auth_algo, p.ipsec_policies.ike_prf_algo,
          p.ipsec_policies.ike_diffie_hellman_group, p.ipsec_policies.child_cipher_algo,
          p.ipsec_policies.child_auth_algo, p.ipsec_policies.child_pfs_group,
        ])),
        toset(["des", "tripledes", "md5", "prfmd5", "group1", "group2", "group5"]),
      )) == 0
    ])
    error_message = "ipsec_policies must not use DES, 3DES, MD5 or DH groups 1, 2 or 5 (deprecated in MX 27.1)."
  }
}

variable "third_party_vpn_peer_secrets" {
  type        = map(string)
  description = "Pre-shared keys keyed by third-party VPN peer name. Ephemeral: never stored in state or plans."
  default     = {}
  sensitive   = true
  ephemeral   = true
}
