<#
.SYNOPSIS
    Script automatizado para build e deploy do Frontend (React Vite) no AWS S3 + CloudFront CDN.

.DESCRIPTION
    1. Obtém outputs do Terraform (Bucket S3, CloudFront ID e Backend URL).
    2. Gera o build do Vite com VITE_API_URL apontando para a API no Elastic Beanstalk.
    3. Sincroniza a pasta dist/ com o Bucket S3.
    4. Cria a invalidação de cache no CloudFront para que as mudanças fiquem ativas imediatamente.
#>

$ErrorActionPreference = "Stop"

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "Iniciando Deploy do Frontend no AWS S3/CDN" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan

# 1. Recuperar outputs do Terraform
$TerraformDir = $PSScriptRoot
Push-Location $TerraformDir

try {
    Write-Host "[1/4] Lendo outputs do Terraform..." -ForegroundColor Yellow
    $tfOutputJson = terraform output -json | ConvertFrom-Json

    $s3Bucket = $tfOutputJson.frontend_s3_bucket.value
    $cfDistId = $tfOutputJson.cloudfront_distribution_id.value
    $backendUrl = $tfOutputJson.backend_url.value
    $frontendUrl = $tfOutputJson.frontend_url.value
}
catch {
    Write-Error "Falha ao obter os outputs do Terraform. Certifique-se de ter executado 'terraform apply' com sucesso."
    Pop-Location
    exit 1
}
Pop-Location

Write-Host "  -> Bucket S3: $s3Bucket" -ForegroundColor Green
Write-Host "  -> CloudFront ID: $cfDistId" -ForegroundColor Green
Write-Host "  -> Backend URL: $backendUrl" -ForegroundColor Green

# 2. Build do Frontend
$FrontendDir = Join-Path $PSScriptRoot "..\finance-app-frontend"
Push-Location $FrontendDir

Write-Host "[2/4] Gerando build de produção do Frontend..." -ForegroundColor Yellow
$env:VITE_API_URL = "$backendUrl/api"
npm run build

if ($LASTEXITCODE -ne 0) {
    Write-Error "Build do frontend falhou."
    Pop-Location
    exit 1
}

# 3. Sincronizar com o S3
Write-Host "[3/4] Enviando arquivos estáticos para o S3 (s3://$s3Bucket)..." -ForegroundColor Yellow
aws s3 sync dist/ "s3://$s3Bucket" --delete

if ($LASTEXITCODE -ne 0) {
    Write-Error "Falha ao sincronizar com o S3. Verifique suas credenciais AWS."
    Pop-Location
    exit 1
}
Pop-Location

# 4. Invalidação de Cache do CloudFront
Write-Host "[4/4] Criando invalidação de cache no CloudFront..." -ForegroundColor Yellow
aws cloudfront create-invalidation --distribution-id $cfDistId --paths "/*"

Write-Host "==========================================" -ForegroundColor Green
Write-Host " Deploy do Frontend Concluído com Sucesso!" -ForegroundColor Green
Write-Host " Acesse em: $frontendUrl" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Green
