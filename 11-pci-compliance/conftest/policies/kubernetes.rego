package main

import future.keywords.contains
import future.keywords.if

# PCI DSS Req 6.3.3 — No privileged containers
deny contains msg if {
    input.kind == "Deployment"
    container := input.spec.template.spec.containers[_]
    container.securityContext.privileged == true
    msg := sprintf("PCI-REQ6: Container '%s' runs as privileged — violates PCI DSS Req 6.3.3", [container.name])
}

# PCI DSS Req 6.3.3 — No privilege escalation
deny contains msg if {
    input.kind == "Deployment"
    container := input.spec.template.spec.containers[_]
    container.securityContext.allowPrivilegeEscalation == true
    msg := sprintf("PCI-REQ6: Container '%s' allows privilege escalation — violates PCI DSS Req 6.3.3", [container.name])
}

# PCI DSS Req 6.3.3 — Must run as non-root
deny contains msg if {
    input.kind == "Deployment"
    container := input.spec.template.spec.containers[_]
    not container.securityContext.runAsNonRoot
    msg := sprintf("PCI-REQ6: Container '%s' does not enforce runAsNonRoot — violates PCI DSS Req 6.3.3", [container.name])
}

# PCI DSS Req 6.3.1 — No 'latest' image tag
deny contains msg if {
    input.kind == "Deployment"
    container := input.spec.template.spec.containers[_]
    endswith(container.image, ":latest")
    msg := sprintf("PCI-REQ6: Container '%s' uses ':latest' tag — pin to a specific digest for PCI DSS Req 6.3.1", [container.name])
}

deny contains msg if {
    input.kind == "Deployment"
    container := input.spec.template.spec.containers[_]
    not contains(container.image, ":")
    msg := sprintf("PCI-REQ6: Container '%s' has no image tag — pin to a specific version for PCI DSS Req 6.3.1", [container.name])
}

# PCI DSS Req 6.4.1 — Resource limits required (prevent DoS)
deny contains msg if {
    input.kind == "Deployment"
    container := input.spec.template.spec.containers[_]
    not container.resources.limits
    msg := sprintf("PCI-REQ6: Container '%s' has no resource limits — required by PCI DSS Req 6.4.1", [container.name])
}

# PCI DSS Req 7.2.1 — Required labels for access control auditing
required_labels := {"app", "team", "env"}

deny contains msg if {
    input.kind == "Deployment"
    missing := required_labels - {label | input.metadata.labels[label]}
    count(missing) > 0
    msg := sprintf("PCI-REQ7: Deployment '%s' missing required labels: %v", [input.metadata.name, missing])
}

# PCI DSS Req 10.2 — Liveness probe required for availability monitoring
deny contains msg if {
    input.kind == "Deployment"
    container := input.spec.template.spec.containers[_]
    not container.livenessProbe
    msg := sprintf("PCI-REQ10: Container '%s' has no livenessProbe — required for availability monitoring (PCI DSS Req 10.2)", [container.name])
}
