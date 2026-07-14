# fiapx-infra

## Visão Geral

Infraestrutura AWS do sistema **FIAP X**, provisionada via **Terraform** orquestrado com **Terragrunt**, rodando em **Amazon EKS** e integrada a um pipeline **CI/CD** com **GitHub Actions** + análise contínua via **SonarCloud**.

Arquitetura event-driven: upload direto a S3 via URL pré-assinada → evento S3 → SQS → worker `ffmpeg` no EKS → SNS com fan-out para SQS de atualização e SQS.

## Desenho da Arquitetura

### Diagrama de Componentes
![Diagrama de Componentes](docs/diagrama_de_componentes.svg)

### Fluxograma da Solução
![Fluxograma da Solução](docs/fluxograma_da_solucao.jpeg)

## Infraestrutura

### Pré-requisitos

- **Terraform**: v1.14.2+
- **Terragrunt**: v0.77.0+
- **AWS CLI**: v2.0+
- **kubectl**: v1.28+
- **Conta AWS** com credenciais configuradas

### Arquitetura de Módulos

#### 1. **VPC** (`modules/vpc`)
Rede isolada: VPC, subnets públicas/privadas multi-AZ, IGW, NAT Gateways e route tables.

#### 2. **KMS** (`modules/kms`)
Chaves de criptografia para secrets do EKS e dados at-rest.

#### 3. **IAM** (`modules/iam`)
Roles e policies. Utiliza `LabRole` existente como base para cluster e nodes.

#### 4. **EKS Cluster** (`modules/eks-cluster`)
Control plane Kubernetes gerenciado com logs no CloudWatch e criptografia de secrets via KMS.

#### 5. **Node Group** (`modules/node-group`)
Worker nodes gerenciados com auto scaling (min/max por ambiente) e disco gp3.

#### 6. **ALB** (`modules/alb`)
Application Load Balancer interno encadeado pelo API Gateway, rotas baseadas em path para os serviços no EKS.

#### 7. **API Gateway** (`modules/api-gateway`)
REST API pública integrada ao ALB via HTTP proxy. Injeta header `X-Service-Token` e integra com o Lambda Authorizer.

#### 8. **Lambda Authorizer** (`modules/lambda-authorizer`)
Custom Authorizer que valida JWT chamando `/users/validate` do serviço `fiapx-auth` via ALB.

#### 9. **SNS** (`modules/sns`)
Tópicos pub/sub para fan-out de eventos. Filtros aplicados no nível da subscrição (ex.: `Falha`).

#### 10. **SQS** (`modules/sqs`)
Filas para consumo assíncrono (upload, status, notificações). DLQ opcional, criptografia KMS, política de envio do SNS embutida.

#### 11. **DynamoDB** (`modules/dynamodb`)
Tabelas por bounded context (auth, user, video). On-demand billing.

#### 12. **S3** (`modules/s3`)
Buckets de input (uploads) e output (vídeos processados), com versionamento e lifecycle opcionais.

### Ambientes (Terragrunt)

Layout DRY: `live/<env>/env.hcl` define apenas os valores específicos do ambiente; o restante é compartilhado via `live/_env/*.hcl`.

| Ambiente | Diretório | Descrição |
|----------|-----------|-----------|
| **dev** | `live/dev/` | Desenvolvimento, `force_destroy=true`, nodes 1–4 |
| **prod** | `live/prod/` | Produção, recursos protegidos |

### Comandos Terragrunt

```bash
# Formatação
terragrunt hcl fmt
terraform fmt -recursive modules

# Validar todo o grafo do live/
terragrunt hcl validate --working-dir live

# Plan/Apply de um ambiente inteiro
cd live/dev && terragrunt run --all plan
cd live/dev && terragrunt run --all apply

# Plan/Apply de uma unidade isolada
cd live/dev/eks-cluster && terragrunt plan
cd live/dev/eks-cluster && terragrunt apply
```

## Estrutura do Projeto

```
fiapx-infra/
│
├── .github/
│   └── workflows/
│       ├── ci-cd.yml                 # Orquestrador: sonar → plan → apply → kubernetes-setup
│       ├── sonar-scan.yml            # SonarCloud
│       ├── terragrunt-plan.yml       # Plan reutilizável
│       ├── terragrunt-apply.yml      # Apply reutilizável (só em main)
│       ├── terragrunt-destroy.yml    # Destroy manual (workflow_dispatch + confirmação)
│       └── kubernetes-setup.yml      # Configura kubectl, instala KEDA e Metrics Server
│
├── bin/                              # Lambda Authorizer (Go module standalone)
│   ├── lambda-authorizer.go          # Custom authorizer: valida JWT via /users/validate
│   ├── go.mod
│   ├── go.sum
│   └── authorizer.zip                # Artefato compilado consumido pelo módulo Terraform
│
├── modules/                          # Módulos Terraform
│   ├── vpc/
│   ├── kms/
│   ├── iam/
│   ├── eks-cluster/
│   ├── node-group/
│   ├── alb/
│   ├── api-gateway/
│   ├── lambda-authorizer/
│   ├── sns/
│   ├── sqs/
│   ├── dynamodb/
│   └── s3/
│
├── live/                             # Terragrunt live config
│   ├── _env/                         # Envcommon (unit defs compartilhados)
│   ├── dev/
│   │   ├── env.hcl                   # Valores específicos do ambiente
│   │   └── <unit>/terragrunt.hcl     # Stub fino (include root + env)
│   └── prod/
│
├── root.hcl                          # Backend S3 + provider AWS
└── sonar-project.properties          # SonarCloud
```

## CI/CD Pipeline

Acionado em:
- **Push** na branch `main`
- **Pull Requests** em qualquer branch

### Jobs

#### **1. sonar-scan**
Análise de qualidade e segurança via SonarCloud (`sonar-project.properties`).

#### **2. terragrunt-plan**
Depende de `sonar-scan`. Passos:
1. Checkout
2. Setup Terraform + Terragrunt
3. Configuração de credenciais AWS
4. `terragrunt hcl fmt --check`
5. `terraform fmt -check -recursive modules`
6. `terragrunt hcl validate --working-dir live`
7. `terragrunt run --all plan`

#### **3. terragrunt-apply**
Depende de `terragrunt-plan`. Apenas na branch `main` ou `workflow_dispatch`. Executa `terragrunt run --all apply` no ambiente alvo.

#### **4. kubernetes-setup**
Depende de `terragrunt-apply`. Apenas na branch `main` ou `workflow_dispatch`. Passos:
1. Checkout
2. Configuração de credenciais AWS
3. `aws eks update-kubeconfig` para o cluster do ambiente
4. Instalação do Helm
5. Deploy do **KEDA**
6. Deploy do **Metrics Server**

#### **[Manual] terragrunt-destroy**
Acionado apenas via `workflow_dispatch`. Requer campo `confirm_destroy = "CONFIRM"`. Executa `terragrunt run --all --non-interactive destroy` no ambiente selecionado.
