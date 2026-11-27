# First Pod (local only)
Create a kind cluster (`kind create cluster --name eks-learning`), check `kubectl config current-context` is `kind-eks-learning`, then from repo root:

```sh
kubectl apply -f labs/01-first-pod/pod.yaml
kubectl wait --for=condition=Ready pod/hello-pod --timeout=120s
kubectl get pods -o wide
kubectl describe pod hello-pod
kubectl logs hello-pod
kubectl exec -it hello-pod -- sh
```
Inside the container inspect `id`, `ls /`, then `exit`. Delete with `kubectl delete -f labs/01-first-pod/pod.yaml`. Does it return? Why? Record actual observations, not expected results. Explain Pod versus container, node and control plane.
