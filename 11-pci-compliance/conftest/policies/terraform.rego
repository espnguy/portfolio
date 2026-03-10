package main

import future.keywords.contains
import future.keywords.if

# PCI DSS Req 4.2.1 — Storage must use HTTPS (secure transfer)
deny contains msg if {
    input.resource.azurerm_storage_account[name].enable_https_traffic_only == false
    msg := sprintf("PCI-REQ4: Storage account '%s' does not enforce HTTPS — violates PCI DSS Req 4.2.1", [name])
}

# PCI DSS Req 2.2.7 — App Service must enforce TLS 1.2+
deny contains msg if {
    input.resource.azurerm_linux_web_app[name]
    input.resource.azurerm_linux_web_app[name].site_config[_].minimum_tls_version != "1.2"
    msg := sprintf("PCI-REQ4: App Service '%s' does not enforce TLS 1.2 — violates PCI DSS Req 4.2.1", [name])
}

# PCI DSS Req 8.6.1 — Use managed identity, not stored credentials
deny contains msg if {
    input.resource.azurerm_linux_web_app[name]
    not input.resource.azurerm_linux_web_app[name].identity
    msg := sprintf("PCI-REQ8: App Service '%s' has no managed identity — use MSI instead of credentials (PCI DSS Req 8.6.1)", [name])
}

# PCI DSS Req 3.5.1 — Key Vault purge protection must be enabled
deny contains msg if {
    input.resource.azurerm_key_vault[name].purge_protection_enabled == false
    msg := sprintf("PCI-REQ3: Key Vault '%s' does not have purge protection — violates PCI DSS Req 3.5.1", [name])
}

# PCI DSS Req 1.3.1 — No unrestricted inbound on NSG
deny contains msg if {
    rule := input.resource.azurerm_network_security_rule[name]
    rule.access == "Allow"
    rule.direction == "Inbound"
    rule.source_address_prefix == "*"
    rule.destination_port_range == "*"
    msg := sprintf("PCI-REQ1: NSG rule '%s' allows unrestricted inbound — violates PCI DSS Req 1.3.1", [name])
}
