# Detalhes Tecnicos da Infraestrutura - Finance App

Este documento reune o detalhamento de engenharia da infraestrutura na AWS para suportar a carga de trabalho do **Finance App** (PostgreSQL, Redis 7, Backend Python, Frontend React/Nginx e uploads de documentos).

---

## 1. Seguranca e Acesso Administrativo (Zero-Trust)

### AWS Systems Manager (SSM)
* **Sem Porta 22 Aberta:** O Security Group libera apenas trafego HTTP (80) e HTTPS (443) para o publico. A porta 22 (SSH) fica restrita ao IP administrativo cadastrado em `allowed_ssh_ip` (padrao `127.0.0.1/32`).
* **Sessoes e Execucao de Comandos:** A administracao e os deploys automaticos ocorrem via **AWS Systems Manager (Fleet Manager / Session Manager / Run Command)**, com autenticacao IAM e auditoria no CloudTrail.

### IAM Role e Instance Profile
* **Role de Maquina:** Criada com o nome `${project_name}-ec2-role` com relacao de confianca estrita para `ec2.amazonaws.com`.
* **Politicas Vinculadas:**
  1. `AmazonSSMManagedInstanceCore`: Permite registro e comunicacao da instancia com o agente SSM.
  2. `AmazonEC2ContainerRegistryReadOnly`: Permite `docker pull` das imagens privadas no Amazon ECR diretamente pela instancia, sem necessitar de chaves de acesso estaticas gravadas em arquivos locais.
  3. `Finance App S3 Backup Policy`: Politica de privilegio minimo que concede exclusivamente `s3:PutObject`, `s3:GetObject` e `s3:ListBucket` no bucket de backup do projeto.
* **Resolucao de Consistencia Eventual:** O modulo IAM implementa um recurso `time_sleep` de 30 segundos (`hashicorp/time`), garantindo que o Instance Profile e seus anexos estejam totalmente propagados pela AWS antes de a EC2 ser criada, eliminando falhas de *Invalid Parameter Value*.

---

## 2. Dimensionamento e Otimizacao da EC2

A stack do Finance App executa quatro containers centrais:
1. `frontend`: React / Nginx.
2. `backend`: API Python.
3. `db`: PostgreSQL 15.
4. `redis`: Redis 7-Alpine para cache e sessoes.

### Tipo de Instancia e Memoria Swap
* **Instancia Padrao:** `t3.small` (2 vCPUs, 2 GB de RAM fisica).
* **Swap de 4GB via User Data:** Configurado via `dd`, `mkswap`, `swapon` e persistido em `/etc/fstab`. O swap garante que operacoes mais pesadas, compilacoes ou uploads volumosos nao disparem o OOM Killer do kernel Linux.
* **Alternativa Free-Tier:** Caso desejado, a variavel `instance_type` pode ser alterada para `t3.micro` (1 GB RAM), onde o Swap de 4GB passa a ser fundamental para manter a estabilidade.

### Disco e Armazenamento Persistente
* **Disco Raiz:** 30 GB `gp3` com 3.000 IOPS de baseline e 125 MB/s de throughput.
* **Diretorios de Persistencia no Host:**
  * `/home/ubuntu/app/uploads`: Diretorio montado no backend para armazenamento dos arquivos fisicos originais.
  * `/home/ubuntu/app/data/postgres`: Dados do PostgreSQL.
  * `/home/ubuntu/app/data/redis`: Dump de persistencia do Redis.
  * `/home/ubuntu/app/certbot/conf`: Certificados e chaves SSL do Let's Encrypt mantidos pelo container Certbot.
  * `/home/ubuntu/app/certbot/www`: Raiz de desafio HTTP-01 (`.well-known/acme-challenge`) compartilhado entre Nginx e Certbot.

### Enderecamento de Rede (Elastic IP)
* Diferente de setups com IPs publicos efemeros, o modulo EC2 inclui um **Elastic IP (EIP)** estatico por padrao (`enable_eip = true`).
* Isso assegura que paralisacoes, reinicializacoes ou manutencoes da instancia nao alterem o IP publico, preservando apontamentos de DNS (Registro A).

---

## 3. Registros de Containers (Amazon ECR)

O ecossistema provisiona dois repositorios privados distintos:
1. `${project_name}-backend`: Imagem do backend.
2. `${project_name}-frontend`: Imagem do frontend React compilado em Nginx.

* **Lifecycle Policy Ativa:** Ambos os repositorios contam com politica de expiracao automatica que mantem as **10 imagens mais recentes**, eliminando custos desnecessarios de armazenamento de imagens antigas.

---

## 4. Bucket S3 de Backups & Automacao Diaria no Host

* **Nome do Bucket:** `${project_name}-backup-` (evita conflitos de nomes globais).
* **Seguranca:** Bloqueio integral de qualquer acesso publico (`block_public_acls = true`, etc.).
* **Criptografia:** AES256 nativa (SSE-S3).
* **Versionamento:** Habilitado para protecao contra exclusao acidental ou sobrescrita incorreta de backups de banco de dados.
* **Rotina Agendada no SO:** O `user_data` cria automaticamente o script executavel `/etc/cron.daily/finance_backup_s3` que realiza o dump comprimido do PostgreSQL e o sincroniza com o bucket S3 via AWS CLI.

---

## 5. Rede (VPC)

* **CIDR:** `10.0.0.0/16`.
* **Subnet Publica:** `10.0.1.0/24` em `us-east-1a`.
* **Custo Zero de Gateways:** NAT Gateway e VPN Gateway estao desativados explicitamente, reduzindo o custo operacional base em mais de US$ 30/mes.

