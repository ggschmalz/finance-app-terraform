data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
}

module "ec2_instance" {
  source  = "terraform-aws-modules/ec2-instance/aws"
  version = "~> 5.0"

  name = "${var.project_name}-ec2"

  instance_type          = var.instance_type
  ami                    = data.aws_ami.ubuntu.id
  key_name               = var.key_name
  vpc_security_group_ids = [var.security_group_id]
  subnet_id              = var.subnet_id
  iam_instance_profile   = var.iam_instance_profile

  root_block_device = [
    {
      volume_size           = var.root_volume_size
      volume_type           = "gp3"
      delete_on_termination = true
    }
  ]

  user_data_replace_on_change = true
  user_data                   = replace(<<-EOT
Content-Type: multipart/mixed; boundary="//"
MIME-Version: 1.0

--//
Content-Type: text/cloud-config; charset="us-ascii"
MIME-Version: 1.0
Content-Transfer-Encoding: 7bit
Content-Disposition: attachment; filename="cloud-config.txt"

#cloud-config
cloud_final_modules:
 - [scripts-user, always]

--//
Content-Type: text/x-shellscript; charset="us-ascii"
MIME-Version: 1.0
Content-Transfer-Encoding: 7bit
Content-Disposition: attachment; filename="userdata.txt"

#!/bin/bash
set -e

# Aguarda liberação de locks de atualizações automáticas do primeiro boot do Ubuntu
while fuser /var/lib/dpkg/lock-frontend >/dev/null 2>&1 || fuser /var/lib/apt/lists/lock >/dev/null 2>&1; do
    echo "Aguardando liberação de lock do apt..."
    sleep 3
done

export DEBIAN_FRONTEND=noninteractive
apt-get update -y
apt-get install -y ca-certificates curl gnupg lsb-release git unzip snapd jq

if [ ! -f /swapfile ]; then
    dd if=/dev/zero of=/swapfile bs=1M count=${var.swap_size_mb}
    chmod 600 /swapfile
    mkswap /swapfile
    swapon /swapfile
    echo '/swapfile none swap sw 0 0' >> /etc/fstab
fi

mkdir -p /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor --yes -o /etc/apt/keyrings/docker.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null
apt-get update -y
apt-get install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin

if ! command -v aws &> /dev/null; then
    curl -fsSL "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
    unzip -q -o awscliv2.zip
    ./aws/install
    rm -rf awscliv2.zip aws
fi

systemctl enable docker
systemctl start docker

while ! id "ubuntu" &>/dev/null; do sleep 1; done
usermod -aG docker ubuntu

mkdir -p /home/ubuntu/app/uploads
mkdir -p /home/ubuntu/app/data/postgres
mkdir -p /home/ubuntu/app/data/redis
mkdir -p /home/ubuntu/app/certbot/conf
mkdir -p /home/ubuntu/app/certbot/www
chown -R ubuntu:ubuntu /home/ubuntu/app

if [ -n "${var.s3_backup_bucket}" ]; then
    echo "FINANCE_BACKUP_S3_BUCKET=${var.s3_backup_bucket}" >> /etc/environment
fi

cat << 'CRONEOF' > /etc/cron.daily/finance_backup_s3
#!/bin/bash
# Automação de Backup do Banco de Dados para o Amazon S3
set -e
BUCKET_NAME="${var.s3_backup_bucket}"
if [ -z "$BUCKET_NAME" ]; then
    if [ -f /etc/environment ]; then
        BUCKET_NAME=$(grep FINANCE_BACKUP_S3_BUCKET /etc/environment | cut -d '=' -f2 | tr -d '"')
    fi
fi

if [ -n "$BUCKET_NAME" ] && command -v docker &>/dev/null; then
    if docker ps -q -f name=finance-app-db-prod | grep -q .; then
        TIMESTAMP=$(date +%Y%m%d_%H%M%S)
        BACKUP_FILE="/tmp/finance_db_backup_$TIMESTAMP.sql.gz"
        docker exec finance-app-db-prod pg_dumpall -U finance_user 2>/dev/null | gzip > "$BACKUP_FILE" || true
        if [ -s "$BACKUP_FILE" ]; then
            aws s3 cp "$BACKUP_FILE" "s3://$BUCKET_NAME/backups/finance_db_backup_$TIMESTAMP.sql.gz" --sse AES256
            rm -f "$BACKUP_FILE"
        fi
    fi
fi
CRONEOF
chmod 755 /etc/cron.daily/finance_backup_s3

snap install amazon-ssm-agent --classic
systemctl enable snap.amazon-ssm-agent.amazon-ssm-agent.service
systemctl restart snap.amazon-ssm-agent.amazon-ssm-agent.service

--//--
EOT
  , "\r\n", "\n")

  tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

resource "aws_eip" "finance_eip" {
  count    = var.enable_eip ? 1 : 0
  instance = module.ec2_instance.id
  domain   = "vpc"

  tags = {
    Name        = "${var.project_name}-eip"
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

