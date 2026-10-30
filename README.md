# Finance App - Infraestrutura como Codigo (AWS + GitLab CI + Terraform)

Infraestrutura como Codigo (IaC) e arquitetura de implantacao em nuvem para o ecossistema **Finance App**, focada em **baixo custo**, **seguranca Zero-Trust** e **automacao GitOps via AWS Systems Manager (SSM)** (sem uso de Terraform Cloud).

---

## 🏗️ Arquitetura do Sistema

```text
[ Usuario / Navegador ]
       │ HTTP (80) / HTTPS (443)
       ▼
┌───────────────────────────────── AWS (us-east-1) ──────────────────────────────────┐
│  Elastic IP Fixo (Apontamento de DNS Seguro)                                       │
│  └── VPC (10.0.0.0/16) - 1 AZ (us-east-1a)                                         │
│       └── Subnet Publica (10.0.1.0/24)                                             │
│            │                                                                       │
│            ├── Security Group: 80, 443 (Abertos) | 22 (Restrito a IP Autorizado)  │
│            │                                                                       │
│            └── EC2 (t3.small - 2 vCPU, 2GB RAM + 4GB Swap - 30GB gp3)              │
│                 ├── Docker Engine V2 + Docker Compose                              │
│                 ├── AWS CLI v2 + Agente AWS SSM                                    │
│                 ├── Containers em Execucao:                                        │
│                 │    ├── Frontend: React + Nginx (Porta 80)                        │
│                 │    ├── Backend: API Python (Porta 8000)                          │
│                 │    ├── Banco de Dados: PostgreSQL 15 (Porta 5432)                │
│                 │    └── Cache & Sessoes: Redis 7-Alpine (Porta 6379)              │
│                 │                                                                  │
│                 └── IAM Instance Profile:                                          │
│                      ├── AmazonSSMManagedInstanceCore (Deploy & Shell via SSM)     │
│                      ├── AmazonEC2ContainerRegistryReadOnly (Pull de imagens ECR)  │
│                      └── Finance App S3 Backup Policy (Backups de Banco e Uploads) │
│                                                                                    │
│  Servicos Gerenciados de Suporte:                                                  │
│  ├── Amazon ECR:                                                                   │
│  │    ├── finance-app-backend (Retencao das ultimas 10 imagens)                    │
│  │    └── finance-app-frontend (Retencao das ultimas 10 imagens)                   │
│  └── Amazon S3:                                                                    │
│       └── finance-app-backup-xxxxxx (Criptografia AES256, Versionado, Privado)     │
└────────────────────────────────────────────────────────────────────────────────────┘
```

---

## 📁 Estrutura do Repositorio

```text
.
├── modules/                         # Modulos locais reutilizaveis
│   ├── ec2/                         # Instancia EC2, User Data, 4GB Swap, EIP e Diretorios
│   ├── ecr/                         # Repositorios ECR (Backend e Frontend) com Lifecycle Policy
│   ├── iam/                         # Roles, Policies e Instance Profile com delay de propagacao
│   ├── s3/                          # Bucket S3 criptografado para backups de banco e uploads
│   ├── security_group/              # Firewall de rede (HTTP, HTTPS e contingencia SSH)
│   └── vpc/                         # Rede VPC e subnets otimizadas (sem custos de NAT Gateway)
├── prod/                            # Ambiente de Producao
│   ├── main.tf                      # Orquestracao de modulos (sem Terraform Cloud)
│   ├── variables.tf                 # Definicao e tipagem de variaveis
│   ├── outputs.tf                   # IPs publicos, IDs de recursos e URLs do ECR
│   ├── terraform.tfvars.example     # Modelo documentado de preenchimento de variaveis
│   └── README.md                    # Guia rapido de execucao do ambiente prod
├── DOCUMENTATION_INFRA.md           # Detalhes arquiteturais e decisoes tecnicas
├── DOCUMENTATION_DEPLOY.md          # Guia passo a passo de CI/CD e automacao com GitLab
└── README.md                        # Documentacao principal
```

---

## 🚀 Fluxo de Trabalho GitOps (Sem Exposicao de SSH)

1. **Infraestrutura (IaC):**
   * O provisionamento da infraestrutura e executado via CLI do Terraform no diretorio `prod/` (sem dependencia do Terraform Cloud).
2. **Aplicacao (Finance App):**
   * Pushes na branch `main` do repositorio da aplicacao disparam a pipeline do GitLab CI.
   * O GitLab constroi as imagens Docker do Frontend e Backend e as envia para o **Amazon ECR**.
   * O GitLab envia comandos de deploy diretamente para o servidor usando o **AWS Systems Manager (SSM Run Command)**, eliminando a necessidade de chaves SSH expostas na pipeline.

---

## 📚 Documentacao Tecnica Aprofundada

* 📖 [Detalhes Tecnicos da Infraestrutura](DOCUMENTATION_INFRA.md) - Especificacoes de sizing, banco de dados, Swap e IAM.
* 🚀 [Guia de Automacao e Deploy com GitLab CI](DOCUMENTATION_DEPLOY.md) - Configuracao de variaveis e scripts de pipeline.
* 🛠️ [Execucao Local no Ambiente Prod](prod/README.md) - Passo a passo para aplicar o Terraform via CLI.
