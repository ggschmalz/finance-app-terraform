# Infraestrutura como Código (IaC) com Terraform na AWS

Este diretório contém a infraestrutura completa do **Finance App** provisionada na **Amazon Web Services (AWS)** via **Terraform**.

---

## 🏛️ Arquitetura Provisionada

```
                                  [ Navegador Web ]
                                     |          |
              +----------------------+          +----------------------+
              | (HTTPS / SPA)                                          | (REST API)
              v                                                        v
   [ AWS CloudFront (CDN) ]                                  [ AWS Elastic Beanstalk ]
              |                                                        |
              v                                                        v
     [ Amazon S3 Bucket ]                                   [ Django 6 + Gunicorn ]
    (React 19 / Vite dist)                                      (Python 3.12 EC2)
                                                                       |
                                                                       v
                                                             [ Amazon RDS PostgreSQL ]
                                                                (db.t4g.micro / 5432)
```

1. **Camada de Rede (`modules/networking`):**
   - VPC isolada com DNS e Hostnames habilitados.
   - 2 Subnets Públicas (para instâncias do Elastic Beanstalk).
   - 2 Subnets de Banco de Dados em AZs distintas (para o RDS Subnet Group).
   - Security Groups:
     - `backend-sg`: Libera portas 80 e 443 para acesso web.
     - `rds-sg`: Libera porta 5432 **exclusivamente** para requisições com origem no `backend-sg`.

2. **Banco de Dados (`modules/rds`):**
   - Instância **PostgreSQL 16** no Amazon RDS.
   - Classe `db.t4g.micro` (ou `db.t3.micro`), elegível ao **AWS Free Tier**.
   - Armazenamento GP3 limitado a 20 GB (sem custo adicional no Free Tier).
   - Acesso público desativado para máxima segurança.

3. **Backend (`modules/backend_eb`):**
   - Aplicação e Ambiente **AWS Elastic Beanstalk** com stack Amazon Linux 2023 / Python 3.12.
   - Modo `SingleInstance` (elimina custos fixos de Load Balancer).
   - IAM Instance Profile configurado com permissões mínimas necessárias.
   - Injeção automática das variáveis de banco de dados (`DB_HOST`, `DB_NAME`, `DB_USER`, `DB_PASSWORD`), `SECRET_KEY`, `GOOGLE_OAUTH2_CLIENT_ID` e `CORS_ALLOWED_ORIGINS`.

4. **Frontend (`modules/frontend_s3_cf`):**
   - Bucket **Amazon S3** privado com bloqueio total de acesso público direto.
   - **CloudFront CDN** com Origin Access Control (OAC) e suporte a HTTPS global.
   - Regras de roteamento para Single Page Application (SPA), redirecionando erros 403/404 para `/index.html` com status 200 (garantindo o funcionamento do React Router).

---

## 📋 Pré-requisitos

1. **Ferramentas Instaladas:**
   - Terraform CLI (`terraform -version` >= 1.5.0)
   - AWS CLI (`aws --version` >= 2.0)
   - Node.js e npm (para o build do frontend)
   - Python 3.12+

2. **Configuração das Credenciais AWS:**
   No terminal, configure suas chaves de acesso:
   ```bash
   aws configure
   ```
   Informe:
   - `AWS Access Key ID`
   - `AWS Secret Access Key`
   - `Default region name`: `us-east-1` (ou a região de sua escolha)
   - `Default output format`: `json`

---

## 🚀 Passo a Passo de Execução

### 1. Configurar Variáveis
Navegue até a pasta `terraform`:
```bash
cd terraform
```

Crie o seu arquivo de variáveis a partir do exemplo:
```powershell
Copy-Item terraform.tfvars.example terraform.tfvars
```

Abra o arquivo `terraform.tfvars` e altere pelo menos:
- `db_password`: Defina uma senha forte para o banco de dados.
- `django_secret_key`: Defina uma chave aleatória e segura para o Django.

### 2. Inicializar e Validar o Terraform
```bash
terraform init
terraform validate
```

### 3. Visualizar o Plano de Execução
```bash
terraform plan
```
O Terraform exibirá todos os recursos que serão criados na sua conta AWS sem aplicar nenhuma alteração ainda.

### 4. Provisionar a Infraestrutura
```bash
terraform apply
```
Digite `yes` quando solicitado. O provisionamento levará cerca de 5 a 10 minutos (tempo padrão para criação do RDS e do Elastic Beanstalk).

Ao final, o Terraform exibirá os **Outputs**, contendo:
- `frontend_url`: URL do CloudFront para acessar a aplicação.
- `backend_url`: URL do Elastic Beanstalk onde a API Django está respondendo.
- `frontend_s3_bucket`: Nome do bucket para onde a build deve ser enviada.
- `cloudfront_distribution_id`: ID para invalidação de cache.
- `rds_endpoint`: Endpoint do banco PostgreSQL.

---

## 📦 Deploy das Aplicações

Após o término do `terraform apply`:

### 1. Deploy do Backend (Django API)
Execute o script automatizado:
```powershell
.\deploy_backend.ps1
```
Esse script empacota o código do backend (respeitando `.ebextensions/` e `Procfile`), envia para o Elastic Beanstalk e dispara a execução de migrações e inicialização do Gunicorn.

### 2. Deploy do Frontend (React Vite)
Execute o script automatizado:
```powershell
.\deploy_frontend.ps1
```
Esse script lê os outputs do Terraform, gera a build do Vite com a URL correta da API, envia os arquivos estáticos para o S3 e invalida o cache do CloudFront.

---

## 🔐 Configuração do Google OAuth2

No [Google Cloud Console](https://console.cloud.google.com/apis/credentials):
1. Acesse o seu Client ID OAuth 2.0 configurado.
2. Em **Origens JavaScript autorizadas**, adicione a URL gerada pelo CloudFront (ex: `https://d123456789.cloudfront.net`).
3. Em **URIs de redirecionamento autorizados**, adicione a mesma URL.

---

## 🧹 Destruição da Infraestrutura (Economia de Custos)

Ao concluir testes, apresentações ou demonstrações do TCC, destrua todos os recursos para zerar qualquer custo:
```bash
terraform destroy
```
Digite `yes` quando solicitado. Todos os recursos (RDS, Beanstalk, S3, CloudFront, VPC) serão removidos de forma limpa e segura.
