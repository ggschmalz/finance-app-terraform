<#
.SYNOPSIS
    Script automatizado para empacotar e publicar o Backend (Django REST) no AWS Elastic Beanstalk.

.DESCRIPTION
    1. Obtém outputs do Terraform (Nome da Aplicação e do Ambiente Beanstalk).
    2. Cria um arquivo .zip limpo com o código-fonte do Django (excluindo venv, .git, caches).
    3. Cria um S3 bucket temporário de deploy ou utiliza o bucket padrão do Elastic Beanstalk.
    4. Atualiza o ambiente Elastic Beanstalk com a nova versão.
#>

$ErrorActionPreference = "Stop"

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "Iniciando Deploy do Backend no Elastic Beanstalk" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan

# 1. Recuperar outputs do Terraform
$TerraformDir = $PSScriptRoot
Push-Location $TerraformDir

try {
    Write-Host "[1/4] Lendo outputs do Terraform..." -ForegroundColor Yellow
    $tfOutputJson = terraform output -json | ConvertFrom-Json

    $appName = "finance-app-backend"
    $envName = "finance-app-dev-env"
    $region = "us-east-1"
    $backendUrl = $tfOutputJson.backend_url.value
}
catch {
    Write-Error "Falha ao obter os outputs do Terraform. Certifique-se de ter executado 'terraform apply' com sucesso."
    Pop-Location
    exit 1
}
Pop-Location

# 2. Empacotar o Backend
$BackendDir = Join-Path $PSScriptRoot "..\finance-app-backend"
$ZipOutput = Join-Path $PSScriptRoot "backend_bundle.zip"

if (Test-Path $ZipOutput) {
    Remove-Item $ZipOutput -Force
}

Write-Host "[2/4] Criando pacote backend_bundle.zip..." -ForegroundColor Yellow
$excludePatterns = @("venv", ".git", "__pycache__", "*.pyc", ".env", "test_db.sqlite3")

Push-Location $BackendDir
# Compacta apenas arquivos relevantes da raiz e pastas necessárias
$filesToZip = Get-ChildItem -Recurse | Where-Object {
    $itemPath = $_.FullName
    $skip = $false
    foreach ($p in $excludePatterns) {
        if ($itemPath -match [regex]::Escape($p)) {
            $skip = $true
            break
        }
    }
    -not $skip
}

Compress-Archive -Path $filesToZip.FullName -DestinationPath $ZipOutput -Force
Pop-Location

$versionLabel = "v-" + (Get-Date -Format "yyyyMMdd-HHmmss")
Write-Host "  -> Pacote gerado com sucesso: $ZipOutput ($versionLabel)" -ForegroundColor Green

# 3. Upload para o S3 do Elastic Beanstalk
Write-Host "[3/4] Enviando pacote para o Elastic Beanstalk..." -ForegroundColor Yellow
# Descobre o bucket padrão do Beanstalk na região
$ebBucket = aws elasticbeanstalk create-storage-location --region $region --query "S3Bucket" --output text

aws s3 cp $ZipOutput "s3://$ebBucket/$appName/$versionLabel.zip"

# 4. Criar Versão e Atualizar Ambiente
Write-Host "[4/4] Atualizando o ambiente Elastic Beanstalk ($envName)..." -ForegroundColor Yellow
aws elasticbeanstalk create-application-version `
    --application-name $appName `
    --version-label $versionLabel `
    --source-bundle S3Bucket="$ebBucket",S3Key="$appName/$versionLabel.zip" `
    --region $region

aws elasticbeanstalk update-environment `
    --environment-name $envName `
    --version-label $versionLabel `
    --region $region

Write-Host "==========================================" -ForegroundColor Green
Write-Host " Deploy do Backend Disparado com Sucesso!" -ForegroundColor Green
Write-Host " O Elastic Beanstalk está aplicando as migrações e atualizando o Gunicorn." -ForegroundColor Cyan
Write-Host " URL da API: $backendUrl" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Green
