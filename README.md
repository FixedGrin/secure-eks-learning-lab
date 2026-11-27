# Secure EKS Learning Lab

A hands-on Kubernetes and AWS security engineering journey. Build a small, understandable environment, investigate its weaknesses, then progressively harden it with reproducible tests and documented decisions.

**Status: v0.1 MVP — implementation supplied, live deployment not yet verified.** Not production-ready. Use only a personal sandbox account.

## Start here

1. Read [architecture](docs/architecture.md) and [roadmap](docs/roadmap.md).
2. Complete the [first Pod](labs/01-first-pod/README.md) and [Deployment](labs/02-deployment/README.md) labs locally.
3. Optionally preview EKS early using the [AWS deployment guide](infrastructure/README.md). Destroy it after the session.
4. Work through the roadmap, adding controls only when you can explain and test them.

## Prerequisites

Git, Docker running Linux containers, kind, kubectl (within one minor version of the cluster), Terraform >=1.8, AWS CLI v2, personal AWS account and a budget alert. Windows PowerShell examples are in the deployment guide. Docker Desktop must be running for kind.

## Local quick start

```sh
kind create cluster --name eks-learning
kubectl config current-context
# Expect kind-eks-learning before applying anything.
kubectl apply -f kubernetes/base/namespace.yaml
kubectl apply -f kubernetes/base/
kubectl -n security-lab rollout status deployment/hello --timeout=180s
kubectl -n security-lab get deploy,rs,pods,svc
kubectl -n security-lab port-forward svc/hello 8080:80
```

Open http://localhost:8080. Stop forwarding with Ctrl+C. Clean up with `kind delete cluster --name eks-learning`.

## Layout

```text
infrastructure/terraform/   AWS resources, one Terraform root
kubernetes/base/            Shared local/cloud workload manifests
labs/                       First practical exercises
docs/                      Roadmap, architecture, threat model, ADRs, notes template
.github/                    Validation and PR template
```

One Terraform root keeps dependencies and state easy to follow. Files separate IAM, networking and EKS without hiding AWS resources behind modules. Kubernetes manifests are independent of cloud provisioning so the same workload runs locally and on EKS. Labs explain experiments; docs record decisions, hypotheses and actual evidence. Later add app/, ECR, security manifests and reusable modules as needed.

## Engineering approach

Build → encounter a problem → investigate → understand → fix → document → improve. Use feature branches, small PRs and sanitised evidence. Distinguish expected from observed results. No real secrets or intentionally vulnerable workloads in the cloud. CI checks formatting/provider schema and basic YAML structure, not live Kubernetes behavior or security compliance. No cloud credentials in CI. See [Security](SECURITY.md).

## Initial limitations

One worker, no HA, public subnets, bootstrap creator admin access, node CNI permissions, mutable image tag, no custom application, no audit logging, no NetworkPolicy enforcement or admission hardening yet. Local Terraform state is private and must be retained until teardown. Commit the generated `.terraform.lock.hcl` after init, never state or actual tfvars. CI action tags are not immutable pins; improve during supply-chain labs.

## License

MIT; see LICENSE. Third-party images and tools have their own licenses.
