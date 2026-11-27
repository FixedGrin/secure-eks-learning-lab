# Deploy to AWS (Windows PowerShell)

## Cost and account safety

Use a personal sandbox, never a work account. Create an AWS Budget alert in the Billing console before deployment. Alerts are not hard spending caps. EKS control plane billing continues even with no nodes; standard support is typically US$0.10/hour and extended support US$0.60/hour. EC2, EBS, public IPv4 and data transfer are additional. Check current Sydney prices at https://aws.amazon.com/eks/pricing/ and https://aws.amazon.com/ec2/pricing/on-demand/. Destroy after every session. No free-tier assumption. Provisioning may take tens of minutes. `enable_nodes = false` provisions only control plane and networking, not a usable workload cluster.

## 1. Authenticate

Prefer temporary credentials from an existing IAM Identity Center setup:

```powershell
aws configure sso --profile eks-lab
aws sso login --profile eks-lab
$env:AWS_PROFILE = "eks-lab"
$env:AWS_REGION = "ap-southeast-2"
aws sts get-caller-identity
```

If you already have a working named CLI profile, use that instead. SSO requires prior account configuration and permission assignment; it isn't automatically available to every personal AWS account. Alternatively configure an existing non-root IAM user's CLI profile with `aws configure --profile eks-lab` (long-lived keys are less desirable; keep them outside Git and rotate). Never use root credentials. Clear stale AWS_ACCESS_KEY_ID, AWS_SECRET_ACCESS_KEY and AWS_SESSION_TOKEN environment variables if they override the intended profile. Use a dedicated provisioning identity with permissions for EKS, EC2/VPC, IAM role creation/attachment and PassRole, and related service-linked roles. This MVP does not create the bootstrap identity or a least-privilege provisioning policy. Reuse the same identity for kubectl and teardown.

## 2. Configure and plan

From repo root:

```powershell
aws eks describe-cluster-versions --region ap-southeast-2 --query "clusterVersions[?status=='STANDARD_SUPPORT'].clusterVersion" --output table
(Invoke-RestMethod 'https://checkip.amazonaws.com').Trim()
Set-Location infrastructure/terraform
Copy-Item terraform.tfvars.example terraform.tfvars
```

Edit terraform.tfvars: use your intended 12-digit AWS account ID (from STS), your public IPv4 with `/32`, and a Kubernetes version currently in standard support. If the version query returns no rows, run `aws eks describe-cluster-versions --region ap-southeast-2` and inspect the support status fields. Choose a version with ample remaining standard support. Do not use the example placeholders. If your public IP changes, update the CIDR and apply again. Avoid 0.0.0.0/0. The IP lookup contacts an AWS-operated service.

```powershell
terraform init
terraform fmt -recursive
terraform validate
terraform plan -out=lab.tfplan
```

Inspect the plan and verify account, region, network, single worker, IAM and API CIDR. Terraform uses the same AWS credential chain as CLI. Account allowlist guards accidental cross-account deployment. Keep state, plan and tfvars private. Commit `.terraform.lock.hcl` after init. When satisfied:

```powershell
terraform apply lab.tfplan
Remove-Item lab.tfplan
```

If apply fails, inspect state and errors; do not discard state. Refresh expired SSO credentials and re-plan. Do not create duplicate resources manually.

## 3. Connect and smoke test

```powershell
$cluster = terraform output -raw cluster_name
$region = terraform output -raw region
aws eks update-kubeconfig --name $cluster --region $region --alias eks-learning-aws
kubectl config current-context
kubectl get nodes -o wide
kubectl auth can-i get pods --all-namespaces
Set-Location ../..
kubectl --context eks-learning-aws apply -f kubernetes/base/namespace.yaml
kubectl --context eks-learning-aws apply -f kubernetes/base/
kubectl --context eks-learning-aws -n security-lab rollout status deployment/hello --timeout=180s
kubectl --context eks-learning-aws -n security-lab get pods,svc
kubectl --context eks-learning-aws -n security-lab port-forward svc/hello 8080:80
```

Expected: context `eks-learning-aws`, one Ready node, one available replica, nginx response at http://localhost:8080. These are expected outcomes, not tested results. If no nodes were enabled, skip workload steps. In another terminal `Invoke-WebRequest http://localhost:8080` should return HTTP 200. Stop port-forward with Ctrl+C. If Pending, inspect `kubectl describe pod` and node readiness. If API times out, verify current public IP. If Unauthorized, verify profile and original cluster creator identity; IAM authentication and Kubernetes authorization are distinct.

## 4. Destroy and verify

From root, if deployed and reachable:

```powershell
kubectl --context eks-learning-aws delete -f kubernetes/base/namespace.yaml --ignore-not-found
Set-Location infrastructure/terraform
aws sts get-caller-identity
terraform plan -destroy
terraform destroy
terraform state list
aws eks list-clusters --region ap-southeast-2
```

Review and confirm destroy interactively. If endpoint is unreachable, Terraform can still destroy the baseline infrastructure (no Kubernetes provider in this stack). Verify state list is empty, cluster absent, and project-tagged EC2 instances, EBS volumes, network interfaces and VPC removed in the AWS console; inspect Billing later for lagging charges. If future labs create load balancers or persistent volumes, delete those Kubernetes resources and wait for AWS cleanup before destroying the cluster. Do not delete state until confirmed clean. Optional local kubeconfig cleanup: `kubectl config delete-context eks-learning-aws` (does not delete AWS resources).

## References

- https://docs.aws.amazon.com/cli/latest/userguide/cli-configure-sso.html
- https://docs.aws.amazon.com/eks/latest/userguide/create-cluster.html
- https://docs.aws.amazon.com/eks/latest/userguide/config-cluster-endpoint.html
- https://docs.aws.amazon.com/eks/latest/userguide/access-entries.html
- https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/eks_cluster
