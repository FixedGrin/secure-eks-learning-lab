# Learning roadmap

Follow the local-first sequence; the cloud smoke test is available early as an optional preview. Check boxes only after collecting evidence.

- [ ] 01 Local kind cluster — explain control plane and nodes.
- [ ] 02 Pod — inspect container and deletion behavior.
- [ ] 03 Deployment — prove reconciliation and Git/live drift.
- [ ] 04 Service — prove stable DNS across Pod replacement.
- [ ] 05 Namespaces — distinguish scope from isolation.
- [ ] 06 RBAC — prove allowed reads and denied writes/secrets using impersonation.
- [ ] 07 SecurityContext — compare root, capabilities, seccomp and filesystem controls locally.
- [ ] 08 Pod Security Admission — prove restricted rejection and compliant admission.
- [ ] 09 NetworkPolicy — choose a supporting CNI, prove allowed and denied paths including DNS.
- [ ] 10 Secrets — fake values only; compare storage, RBAC and file injection.
- [ ] 11 Terraform EKS — recreate cleanly and explain networking and cost.
- [ ] 12 EKS Access Entries — explicit admin/read-only identities and safe can-i checks.
- [ ] 13 Pod Identity — prove access to permitted S3 object and denial to another; separate CNI role.
- [ ] 14 ECR — build own application, scan, SBOM, compare tags and digests.
- [ ] 15 GitHub OIDC — scoped trust and ECR role; no static keys.
- [ ] 16 Logging — reconstruct benign changes and denied actions from audit logs.
- [ ] 17 Admission — enforce workload requirements and prove rejection.
- [ ] 18 Threat modelling — update trust boundaries and control coverage.
- [ ] 19 Attack/detect — controlled overpermission exercise locally and remediation.
- [ ] 20 Capstone — demonstrate defence in depth and residual risks.

For each stage use a branch and PR. Record hypothesis, observed output, failed assumptions, change, positive and negative checks, residual risk and cleanup. Keep raw evidence private; publish sanitised excerpts. Do not fabricate results.
