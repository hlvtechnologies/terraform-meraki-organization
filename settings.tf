resource "meraki_organization_admin" "this" {
  for_each = var.admins

  organization_id       = meraki_organization.this.id
  email                 = each.key
  name                  = each.value.name
  org_access            = each.value.org_access
  authentication_method = each.value.authentication_method
  networks              = each.value.networks
  tags                  = each.value.tags
}

resource "meraki_organization_saml_role" "this" {
  for_each = var.saml_roles

  organization_id = meraki_organization.this.id
  role            = each.key
  org_access      = each.value.org_access
  networks        = each.value.networks
  tags            = each.value.tags
}

resource "meraki_organization_login_security" "this" {
  count = var.login_security != null ? 1 : 0

  organization_id                                     = meraki_organization.this.id
  enforce_password_expiration                         = var.login_security.enforce_password_expiration
  password_expiration_days                            = var.login_security.password_expiration_days
  enforce_different_passwords                         = var.login_security.enforce_different_passwords
  num_different_passwords                             = var.login_security.num_different_passwords
  enforce_strong_passwords                            = var.login_security.enforce_strong_passwords
  minimum_password_length                             = var.login_security.minimum_password_length
  enforce_account_lockout                             = var.login_security.enforce_account_lockout
  account_lockout_attempts                            = var.login_security.account_lockout_attempts
  enforce_idle_timeout                                = var.login_security.enforce_idle_timeout
  idle_timeout_minutes                                = var.login_security.idle_timeout_minutes
  enforce_two_factor_auth                             = var.login_security.enforce_two_factor_auth
  enforce_login_ip_ranges                             = var.login_security.enforce_login_ip_ranges
  login_ip_ranges                                     = var.login_security.login_ip_ranges
  api_authentication_ip_restrictions_for_keys_enabled = var.login_security.api_key_ip_restrictions_enabled
  api_authentication_ip_restrictions_for_keys_ranges  = var.login_security.api_key_ip_restrictions_ip_ranges
}

resource "meraki_organization_snmp" "this" {
  count = var.snmp != null ? 1 : 0

  organization_id = meraki_organization.this.id
  v2c_enabled     = var.snmp.v2c_enabled
  v3_enabled      = var.snmp.v3_enabled
  peer_ips        = var.snmp.peer_ips
}

resource "meraki_organization_policy_object" "this" {
  for_each = var.policy_objects

  organization_id = meraki_organization.this.id
  name            = each.key
  category        = each.value.category
  type            = each.value.type
  cidr            = each.value.cidr
  fqdn            = each.value.fqdn
  ip              = each.value.ip
  mask            = each.value.mask
  group_ids       = each.value.group_ids
}

resource "meraki_appliance_vpn_firewall_rules" "this" {
  count = var.vpn_firewall_rules != null ? 1 : 0

  organization_id     = meraki_organization.this.id
  syslog_default_rule = var.vpn_firewall_rules.syslog_default_rule
  rules               = var.vpn_firewall_rules.rules
}
