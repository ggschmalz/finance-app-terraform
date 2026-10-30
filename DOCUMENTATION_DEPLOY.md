# Guia de Automação e Integração GitLab CI + AWS SSM - Finance App

O deploy da aplicação **Finance App** é push-button e totalmente automatizado via **AWS Systems Manager (SSM)**, eliminando a necessidade de expor chaves SSH na pipeline ou abrir a porta 22 na AWS.

---

## 🔗 Fluxo de Deploy com AWS Systems Manager

```text
[ Git Push na branch main ]
            │
            ▼
┌─────────────────────── GitLab CI Pipeline ────────────────────────┐
│  Estágio 1: Build & Push                                          │
│  ├── Build da imagem do Backend                                   │
│  ├── Build da imagem do Frontend (React + Nginx)                  │
│  └── Push das imagens para o Amazon ECR                           │
│                                                                   │
│  Estágio 2: Deploy na AWS                                         │
│  └── Envio de comando via AWS SSM Run Command para a EC2          │
└───────────────────────────────────┬───────────────────────────────┘
                                    │ AWS SSM (Canal Criptografado)
                                    ▼
┌──────────────────────── Instância EC2 na AWS ─────────────────────┐
│  1. Autenticação no Amazon ECR via IAM Instance Profile           │
│  2. Download/Atualização do docker-compose.yml e .env             │
│  3. docker compose pull                                           │
│  4. docker compose up -d --remove-orphans                         │
│  5. Verificação de status dos containers                          │
└───────────────────────────────────────────────────────────────────┘
```

---

## 🛠️ Configuração do Repositório da Aplicação (finance-app)

No repositório `finance-app` no GitLab, configure as seguintes variáveis em **Settings > CI/CD > Variables**:

| Variável | Descrição | Mascarada |
| :--- | :--- | :---: |
| `AWS_ACCOUNT_ID` | ID de 12 dígitos da conta AWS | Sim |
| `AWS_DEFAULT_REGION` | Região da AWS (ex: `us-east-1`) | Não |
| `AWS_ACCESS_KEY_ID` | Chave de acesso do usuário IAM de deploy | Sim |
| `AWS_SECRET_ACCESS_KEY` | Chave secreta do usuário IAM de deploy | Sim (Protegida) |
| `EC2_INSTANCE_ID` | ID da instância EC2 (gerado no output do Terraform) | Não |
| `S3_BACKUP_BUCKET` | Nome do bucket S3 de backup (gerado no output `s3_backup_bucket` do Terraform) | Não |
| `POSTGRES_USER` | Usuário do banco PostgreSQL (ex: `finance_user`) | Não |
| `POSTGRES_PASSWORD` | Senha do banco PostgreSQL | Sim |
| `POSTGRES_DB` | Nome do banco de dados (ex: `finance_db`) | Não |
| `JWT_SECRET` | Chave secreta forte (64+ caracteres) para tokens JWT / Secret Key | Sim |

---

## 📝 Exemplo de .gitlab-ci.yml para o Projeto Finance App

```yaml
stages:
  - build
  - deploy

variables:
  ECR_REGISTRY: "${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_DEFAULT_REGION}.amazonaws.com"
  PROJECT_NAME: "finance-app"

.docker_build_template:
  image: docker:24.0.5
  services:
    - docker:24.0.5-dind
  before_script:
    - apk add --no-cache aws-cli
    - aws ecr get-login-password --region ${AWS_DEFAULT_REGION} | docker login --username AWS --password-stdin ${ECR_REGISTRY}

build:backend:
  extends: .docker_build_template
  stage: build
  script:
    - docker build -t ${ECR_REGISTRY}/${PROJECT_NAME}-backend:${CI_COMMIT_SHORT_SHA} -t ${ECR_REGISTRY}/${PROJECT_NAME}-backend:latest ./backend
    - docker push ${ECR_REGISTRY}/${PROJECT_NAME}-backend:${CI_COMMIT_SHORT_SHA}
    - docker push ${ECR_REGISTRY}/${PROJECT_NAME}-backend:latest
  rules:
    - if: $CI_COMMIT_BRANCH == "main"

build:frontend:
  extends: .docker_build_template
  stage: build
  script:
    - docker build -t ${ECR_REGISTRY}/${PROJECT_NAME}-frontend:${CI_COMMIT_SHORT_SHA} -t ${ECR_REGISTRY}/${PROJECT_NAME}-frontend:latest ./frontend
    - docker push ${ECR_REGISTRY}/${PROJECT_NAME}-frontend:${CI_COMMIT_SHORT_SHA}
    - docker push ${ECR_REGISTRY}/${PROJECT_NAME}-frontend:latest
  rules:
    - if: $CI_COMMIT_BRANCH == "main"

deploy:prod:
  stage: deploy
  image:
    name: amazon/aws-cli:latest
    entrypoint: [""]
  script:
    - |
      echo "Disparando deploy na instância ${EC2_INSTANCE_ID} via AWS SSM..."

      DOCKER_COMPOSE_B64=$(base64 -w 0 docker-compose.prod.yml 2>/dev/null || base64 -w 0 docker-compose.yml)

      cat <<EOF > ssm_params.json
      {
        "commands": [
          "mkdir -p /home/ubuntu/app/uploads",
          "mkdir -p /home/ubuntu/app/data/postgres",
          "mkdir -p /home/ubuntu/app/data/redis",
          "mkdir -p /home/ubuntu/app/certbot/conf",
          "mkdir -p /home/ubuntu/app/certbot/www",
          "cd /home/ubuntu/app",
          "aws ecr get-login-password --region ${AWS_DEFAULT_REGION} | docker login --username AWS --password-stdin ${ECR_REGISTRY}",
          "echo '${DOCKER_COMPOSE_B64}' | base64 -d > docker-compose.yml",
          "cat << 'ENVEOF' > .env",
          "NODE_ENV=production",
          "ECR_REGISTRY=${ECR_REGISTRY}",
          "IMAGE_TAG=${CI_COMMIT_SHORT_SHA}",
          "AWS_ACCOUNT_ID=${AWS_ACCOUNT_ID}",
          "AWS_DEFAULT_REGION=${AWS_DEFAULT_REGION}",
          "S3_BACKUP_BUCKET=${S3_BACKUP_BUCKET}",
          "POSTGRES_USER=${POSTGRES_USER}",
          "POSTGRES_PASSWORD=${POSTGRES_PASSWORD}",
          "POSTGRES_DB=${POSTGRES_DB}",
          "JWT_SECRET=${JWT_SECRET}",
          "DATABASE_URL=postgresql://${POSTGRES_USER}:${POSTGRES_PASSWORD}@db:5432/${POSTGRES_DB}",
          "REDIS_URL=redis://redis:6379/0",
          "UPLOAD_DIR=/app/uploads",
          "ENVEOF",
          "chmod 600 /home/ubuntu/app/.env",
          "docker compose pull",
          "docker compose up -d --remove-orphans",
          "docker compose ps"
        ]
      }
      EOF

      COMMAND_ID=$(aws ssm send-command \
        --document-name "AWS-RunShellScript" \
        --instance-ids "${EC2_INSTANCE_ID}" \
        --parameters file://ssm_params.json \
        --region "${AWS_DEFAULT_REGION}" \
        --query "Command.CommandId" \
        --output text)

      echo "Comando SSM disparado: $COMMAND_ID. Aguardando conclusão..."

      aws ssm wait command-executed \
        --command-id "$COMMAND_ID" \
        --instance-id "${EC2_INSTANCE_ID}" \
        --region "${AWS_DEFAULT_REGION}"

      echo "Deploy concluído com sucesso!"
  rules:
    - if: $CI_COMMIT_BRANCH == "main"
```

