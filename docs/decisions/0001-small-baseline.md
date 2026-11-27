# ADR 0001 — Small, disposable baseline
Status: accepted for MVP; revisit after networking labs.
Use native AWS Terraform resources in one root, two public subnets, one managed node and a restricted public/private API endpoint. Avoid NAT, load balancers and opaque modules. Trade-offs: no workload HA, public IP exposure, broad node CNI role, local state and manual deployment. Later split modules only when boundaries are understood. Use kind for deliberately insecure experiments. Never weaken the AWS baseline just to reproduce an exercise.
