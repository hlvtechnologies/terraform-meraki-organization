# 📦 Meraki Organization Tofu Module

OpenTofu/Terraform module that creates a [Cisco Meraki organization](https://developer.cisco.com/meraki/api-v1/) and, optionally, manages its administrators, SAML roles, login security, SNMP, policy objects and site-to-site VPN firewall rules. Every optional setting defaults to unmanaged.

## 🚀 Usage

```hcl
module "meraki_organization" {
  source  = "hlvtechnologies/organization"
  version = "~> 0.3"

  org_name               = "Example Organization"
  org_management_details = []

  admins = {
    "admin@example.com" = { name = "Example Admin" }
  }
  saml_roles = {
    meraki_read = { org_access = "read-only" }
  }
  login_security = {
    enforce_two_factor_auth = true
  }
  policy_objects = {
    "Office LAN" = { type = "cidr", cidr = "10.0.0.0/24" }
  }
}
```

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.11.0 |
| <a name="requirement_meraki"></a> [meraki](#requirement\_meraki) | >= 1.9.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_meraki"></a> [meraki](#provider\_meraki) | 1.16.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [meraki_appliance_third_party_vpn_peers.this](https://registry.terraform.io/providers/ciscodevnet/meraki/latest/docs/resources/appliance_third_party_vpn_peers) | resource |
| [meraki_appliance_vpn_firewall_rules.this](https://registry.terraform.io/providers/ciscodevnet/meraki/latest/docs/resources/appliance_vpn_firewall_rules) | resource |
| [meraki_organization.this](https://registry.terraform.io/providers/ciscodevnet/meraki/latest/docs/resources/organization) | resource |
| [meraki_organization_admin.this](https://registry.terraform.io/providers/ciscodevnet/meraki/latest/docs/resources/organization_admin) | resource |
| [meraki_organization_login_security.this](https://registry.terraform.io/providers/ciscodevnet/meraki/latest/docs/resources/organization_login_security) | resource |
| [meraki_organization_policy_object.this](https://registry.terraform.io/providers/ciscodevnet/meraki/latest/docs/resources/organization_policy_object) | resource |
| [meraki_organization_saml_role.this](https://registry.terraform.io/providers/ciscodevnet/meraki/latest/docs/resources/organization_saml_role) | resource |
| [meraki_organization_snmp.this](https://registry.terraform.io/providers/ciscodevnet/meraki/latest/docs/resources/organization_snmp) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_admins"></a> [admins](#input\_admins) | Dashboard administrators keyed by email | <pre>map(object({<br/>    name                  = string<br/>    org_access            = optional(string, "full")<br/>    authentication_method = optional(string, "Email")<br/>    networks = optional(list(object({<br/>      id     = string<br/>      access = string<br/>    })), [])<br/>    tags = optional(list(object({<br/>      tag    = string<br/>      access = string<br/>    })), [])<br/>  }))</pre> | `{}` | no |
| <a name="input_login_security"></a> [login\_security](#input\_login\_security) | Organization login security settings; null leaves them unmanaged | <pre>object({<br/>    enforce_password_expiration       = optional(bool, false)<br/>    password_expiration_days          = optional(number)<br/>    enforce_different_passwords       = optional(bool, false)<br/>    num_different_passwords           = optional(number)<br/>    enforce_strong_passwords          = optional(bool, true)<br/>    minimum_password_length           = optional(number)<br/>    enforce_account_lockout           = optional(bool, false)<br/>    account_lockout_attempts          = optional(number)<br/>    enforce_idle_timeout              = optional(bool, false)<br/>    idle_timeout_minutes              = optional(number)<br/>    enforce_two_factor_auth           = optional(bool, false)<br/>    enforce_login_ip_ranges           = optional(bool, false)<br/>    login_ip_ranges                   = optional(list(string), [])<br/>    api_key_ip_restrictions_enabled   = optional(bool, false)<br/>    api_key_ip_restrictions_ip_ranges = optional(list(string), [])<br/>  })</pre> | `null` | no |
| <a name="input_org_management_details"></a> [org\_management\_details](#input\_org\_management\_details) | n/a | <pre>list(object({<br/>    name  = string<br/>    value = string<br/>  }))</pre> | `[]` | no |
| <a name="input_org_name"></a> [org\_name](#input\_org\_name) | The name of the Meraki organization to create | `string` | `"HLV Technologies LLC"` | no |
| <a name="input_policy_objects"></a> [policy\_objects](#input\_policy\_objects) | Policy objects keyed by name | <pre>map(object({<br/>    category  = optional(string, "network")<br/>    type      = string<br/>    cidr      = optional(string)<br/>    fqdn      = optional(string)<br/>    ip        = optional(string)<br/>    mask      = optional(string)<br/>    group_ids = optional(list(string), [])<br/>  }))</pre> | `{}` | no |
| <a name="input_saml_roles"></a> [saml\_roles](#input\_saml\_roles) | SAML roles keyed by role name | <pre>map(object({<br/>    org_access = string<br/>    networks = optional(list(object({<br/>      id     = string<br/>      access = string<br/>    })), [])<br/>    tags = optional(list(object({<br/>      tag    = string<br/>      access = string<br/>    })), [])<br/>  }))</pre> | `{}` | no |
| <a name="input_snmp"></a> [snmp](#input\_snmp) | Organization SNMP settings (v3 credentials are not managed); null leaves them unmanaged | <pre>object({<br/>    v2c_enabled = optional(bool, false)<br/>    v3_enabled  = optional(bool, false)<br/>    peer_ips    = optional(list(string), [])<br/>  })</pre> | `null` | no |
| <a name="input_third_party_vpn_peer_secrets"></a> [third\_party\_vpn\_peer\_secrets](#input\_third\_party\_vpn\_peer\_secrets) | Pre-shared keys keyed by third-party VPN peer name. Ephemeral: never stored in state or plans. | `map(string)` | `{}` | no |
| <a name="input_third_party_vpn_peers"></a> [third\_party\_vpn\_peers](#input\_third\_party\_vpn\_peers) | Organization third-party (non-Meraki) site-to-site VPN peers, in API order; null leaves them unmanaged. Secrets go in third\_party\_vpn\_peer\_secrets. | <pre>list(object({<br/>    name                  = string<br/>    private_subnets       = list(string)<br/>    peer_id               = optional(string) # existing peers: keep the dashboard ID so updates don't recreate the peer<br/>    public_ip             = optional(string)<br/>    public_hostname       = optional(string)<br/>    remote_id             = optional(string)<br/>    local_id              = optional(string)<br/>    ike_version           = optional(string, "2")<br/>    network_tags          = optional(list(string), ["all"])<br/>    network_ids           = optional(list(string))<br/>    is_route_based        = optional(bool, false)<br/>    ipsec_policies_preset = optional(string, "default") # ignored when ipsec_policies is set<br/>    ipsec_policies = optional(object({                  # custom policies instead of a preset<br/>      ike_cipher_algo          = list(string)<br/>      ike_auth_algo            = list(string)<br/>      ike_prf_algo             = optional(list(string), ["default"])<br/>      ike_diffie_hellman_group = list(string)<br/>      ike_lifetime             = optional(number, 28800)<br/>      child_cipher_algo        = list(string)<br/>      child_auth_algo          = list(string)<br/>      child_pfs_group          = list(string)<br/>      child_lifetime           = optional(number, 3600)<br/>    }))<br/>    priority_in_group                 = optional(number)<br/>    group_number                      = optional(number)<br/>    group_failover_direct_to_internet = optional(bool)<br/>    group_active_active_tunnel        = optional(bool)<br/>    secret_version                    = number # change to push a new secret (e.g. derived from the secret store's version)<br/>  }))</pre> | `null` | no |
| <a name="input_vpn_firewall_rules"></a> [vpn\_firewall\_rules](#input\_vpn\_firewall\_rules) | Organization site-to-site VPN firewall rules (excluding the default rule); null leaves them unmanaged | <pre>object({<br/>    syslog_default_rule = optional(bool) # not returned by the API; leave null unless you need to set it<br/>    rules = list(object({<br/>      comment        = optional(string)<br/>      policy         = string<br/>      protocol       = optional(string, "any")<br/>      src_cidr       = optional(string, "Any")<br/>      src_port       = optional(string, "Any")<br/>      dest_cidr      = optional(string, "Any")<br/>      dest_port      = optional(string, "Any")<br/>      syslog_enabled = optional(bool, false)<br/>    }))<br/>  })</pre> | `null` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_organization_id"></a> [organization\_id](#output\_organization\_id) | n/a |
<!-- END_TF_DOCS -->

## 🤝 Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). This project is licensed under the [MIT License](LICENSE).

## 🧩 Template repository

If you created this repository from a template, see [TEMPLATE.md](TEMPLATE.md) for setup steps.
