# GitOps (Argo CD)

Everything that runs INSIDE the cluster lives here. AWS resources (IAM roles, Pod Identity
associations, KMS, SSM) are in `../modules` + `../envs` (Terraform).

- `apps/<env>/`      Argo CD Applications; the Terraform root app watches this path
                     (`gitops_repo_path = "gitops/apps/staging"` in envs/staging/addons tfvars).
- `platform/<env>/`  Plain manifests synced by the `platform-config` Application.
- `application/chart/`  ONE Helm chart for all microservices, Redis, app secrets, databases
                        and the load balancer routes (templates only).
- `application/environments/<env>/values.yaml`  EVERY setting for that environment (images,
                        replicas, resources, autoscaling, env, probes, ...). Edit this file.

Order (sync waves): 0 Gateway API CRDs + LBC CRDs -> 1 load balancer controller, External Secrets -> 2 platform-config
-> 3 monitoring (kube-prometheus-stack: Prometheus + Grafana) -> 4 travelbooking (the application).

Check the chart before pushing:

    helm lint application/chart -f application/environments/staging/values.yaml
    helm template travelbooking application/chart -f application/environments/staging/values.yaml

Monitoring access (nothing is exposed publicly), then open http://localhost:3000 (user `admin`):

    kubectl -n monitoring port-forward svc/kube-prometheus-stack-grafana 3000:80
    kubectl -n monitoring port-forward svc/kube-prometheus-stack-prometheus 9090:9090

Before first sync replace every `REPLACE_*` value. Never commit secrets or tfstate.
