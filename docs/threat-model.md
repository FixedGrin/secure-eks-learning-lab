# Initial threat model (hypotheses, not verified)
| Threat | MVP treatment | Future evidence |
|---|---|---|
| Wrong AWS account | Provider account allowlist | Plan with incorrect account fails |
| API exposure | Public /32 plus private endpoint | Inspect config; test from permitted network |
| Stolen CI credential | No AWS CI access yet | Scoped OIDC trust and negative test |
| Compromised workload | No mounted Kubernetes API token | Pod Identity, RBAC, NetworkPolicy, IMDS isolation |
| Vulnerable or mutable image | Version tag, not digest | Scan, SBOM, digest pinning |
| Privileged workload | Not hardened yet | Restricted admission and runtime controls |
| Undetected changes | Control-plane logs not enabled yet | Audit logging and reconstruction |
| Leaked secrets | No application secrets | Secrets Manager and scoped access |

Assets: AWS identities, API, nodes, workloads, images, state, CI and future application data. Public worker addresses and node role permissions are residual risks. No sensitive data allowed.
