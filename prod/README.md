# Ambiente de Produção - Finance App (Terraform)

Este diretório contém a declaração de recursos para o ambiente de produção do ecossistema **Finance App** na AWS via Terraform (execução direta / sem Terraform Cloud).

## 🚀 Como Executar

### 1. Pré-requisitos
* Terraform CLI >= 1.3 instalado.
* Credenciais AWS configuradas localmente (`aws configure`).
* Chave SSH (.pem) criada previamente na região `us-east-1`.

### 2. Configurar Variáveis Locais
```bash
cp terraform.tfvars.example terraform.tfvars
# Edite os campos key_name e allowed_ssh_ip
```

### 3. Inicialização e Planejamento
```bash
terraform init
terraform plan
```

### 4. Aplicação da Infraestrutura
```bash
terraform apply
```

## 📋 Recursos Provisionados
1. **VPC & Subnets:** Rede pública otimizada em `us-east-1a` sem custos de NAT Gateway.
2. **Security Group:** Portas 80 (HTTP) e 443 (HTTPS) públicas; porta 22 (SSH) restrita ao IP administrativo.
3. **Instância EC2 + EIP:**
   * Tipo `t3.small` (2 vCPUs, 2GB RAM) com disco gp3 de 30GB.
   * Swap de 4GB configurado automaticamente no boot via `user_data`.
   * Docker Engine, Docker Compose plugin, AWS CLI v2 e AWS SSM Agent pré-instalados.
   * Elastic IP fixo associado para manter DNS estável.
4. **IAM Role & Instance Profile:**
   * Permissão nativa para AWS SSM (Fleet Manager / Run Command).
   * Permissão de leitura para repositórios ECR (`AmazonEC2ContainerRegistryReadOnly`).
   * Permissão restrita para gravação/leitura de backups no S3.
5. **Amazon ECR:**
   * Repositórios dedicados: `finance-app-backend` e `finance-app-frontend`.
   * Regra de retenção para expirar imagens antigas além das 10 mais recentes.
6. **Amazon S3:**
   * Bucket de backup privado com criptografia AES256 e versionamento ativo.

