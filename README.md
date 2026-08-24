# dryrun-infra-eks

Terraform do cluster EKS compartilhado do dry-run: control plane, managed node group,
OIDC provider (IRSA) e add-ons. Faz parte da solução multi-repo descrita em
[`dryrun-infra-core/docs/CONTRACTS.md`](https://github.com/kassimojr/dryrun-infra-core/blob/main/docs/CONTRACTS.md).

## O que este repo cria

- Cluster EKS `dryrun-eks` (Kubernetes 1.31), via módulo oficial
  [`terraform-aws-modules/eks/aws`](https://registry.terraform.io/modules/terraform-aws-modules/eks/aws) pinado em `20.31.6`
- 1 managed node group `dryrun-eks-default` (`t3.large`, min 2 / desired 2 / max 4),
  nas subnets privadas do `dryrun-infra-core` (via `terraform_remote_state`)
- OIDC provider habilitado (IRSA) — as roles das apps ficam nos repos das apps
  (`dryrun-app-processor` e `dryrun-app-consumer`); aqui apenas o provider e os outputs
- Add-ons gerenciados: `vpc-cni`, `coredns`, `kube-proxy`
- Regras de ingress no security group do MSK (`dryrun-infra-msk`, via `terraform_remote_state`)
  liberando os nodes do EKS nas portas 9094 (TLS) e 9098 (SASL/IAM)
- Logging do control plane (`api`, `audit`) para CloudWatch

O namespace `dryrun` é criado via manifest (`k8s/namespace.yaml`), e não via provider
`kubernetes`, para evitar dependência de credenciais do cluster durante o `plan`.

## Dependências (remote state)

| Stack | Key no bucket de estado | Outputs consumidos |
|---|---|---|
| `dryrun-infra-core` | `dryrun-infra-core/terraform.tfstate` | `vpc_id`, `private_subnet_ids` |
| `dryrun-infra-msk` | `dryrun-infra-msk/terraform.tfstate` | `cluster_security_group_id` |

Ordem de apply: `infra-core` → (`infra-sqs`, `infra-msk`, `infra-eks`) → `infra/` das apps.

## Outputs

`cluster_name`, `cluster_endpoint`, `oidc_provider_arn`, `oidc_provider_url`,
`node_security_group_id`.

## Runbook

### 1. Init e apply

O bucket de estado é `dryrun-terraform-state-<account_id>` (bootstrap documentado no
`dryrun-infra-core`). O mesmo nome é passado como variável `state_bucket` para leitura
dos estados remotos.

```bash
cd terraform

ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
STATE_BUCKET="dryrun-terraform-state-${ACCOUNT_ID}"

terraform init -backend-config="bucket=${STATE_BUCKET}"
terraform plan -var "state_bucket=${STATE_BUCKET}"
terraform apply -var "state_bucket=${STATE_BUCKET}"
```

### 2. Configurar kubeconfig

```bash
aws eks update-kubeconfig --region us-east-1 --name dryrun-eks
kubectl get nodes
```

### 3. Criar o namespace `dryrun`

```bash
kubectl apply -f ../k8s/namespace.yaml
```

## Validação local / CI

Sem credenciais AWS (mesmos passos do CI em `.github/workflows/ci.yml`):

```bash
cd terraform
terraform fmt -check -recursive
terraform init -backend=false
terraform validate
```
