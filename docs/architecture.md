# MVP architecture

```mermaid
flowchart TD
  Laptop[Local AWS CLI / Terraform / kubectl] -->|IAM + restricted public API| EKS[EKS managed control plane]
  subgraph VPC[Dedicated VPC: two public subnets in two AZs]
    Node[One managed EC2 worker] --> Pod[nginx Pod]
    Service[ClusterIP Service] --> Pod
    Node --> IGW[Internet gateway]
  end
  EKS -->|private endpoint| Node
```

No application-facing public load balancer. Public node IPs permit outbound image pulls without NAT gateway cost; no SSH access configured. Public subnets are a deliberate learning compromise, not a production recommendation. Node IAM includes CNI permissions temporarily. Cluster creator receives admin via EKS API access management. Later move workers to private subnets, separate CNI identity, explicit human access entries and narrower RBAC. No claim of validated security until tests are recorded.
