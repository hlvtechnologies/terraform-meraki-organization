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
