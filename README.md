# Cloud Infrastructure Automation

Projeto acadêmico baseado na arquitetura de rede ensinada por Vinicius Cavalcanti, com referência principal em https://github.com/uid1root/clc16-network-iac e complementar em https://github.com/uid1root/cloud-automation-network-iac-template.

## Arquitetura

VPC `joao-gabriel-tf_prd` em `us-east-1` (172.16.0.0/16), subnets públicas 1a/1c (172.16.1.0/24 e 172.16.2.0/24) e privadas 1a/1c (172.16.10.0/24 e 172.16.20.0/24). Um IGW, dois NAT Gateways com EIPs, uma rota pública compartilhada e duas rotas privadas. Default Security Group sem regras; VPC Flow Logs para S3. Nenhuma EC2.

## Bootstrap futuro do S3 (não executar nesta fase)

Após autorização e identificação da conta AWS Academy, criar um bucket privado em us-east-1, com Public Access Block completo, versionamento e criptografia padrão SSE-S3 ou SSE-KMS. Conceder ao serviço de VPC Flow Logs somente `s3:PutObject` no prefixo `AWSLogs/<ACCOUNT_ID>/*`, condicionado a `bucket-owner-full-control` e ao ARN de origem apropriado, e `s3:GetBucketAcl` no bucket, conforme a política AWS vigente. Usar `terraform/state/terraform.tfstate` como key do backend; os logs ficarão em `AWSLogs/`. Validar política, conta, região e custos antes de qualquer provisionamento.

O backend é parcial. Fornecer o bucket somente por `-backend-config=bucket=<BUCKET_REAL>` e a variável `flow_logs_bucket_arn` por variável de ambiente ou arquivo local ignorado pelo Git. Não copiar ARNs nem contas das referências. `terraform init -backend=false` permite validação sem bucket e sem credenciais.

## Segurança e deploy

O workflow de PR executa fmt, init sem backend, validate e Checkov. O workflow de deploy somente aceita execução manual e contém plan, sem apply. Secrets aparecem apenas como referências e não foram configurados. Não executar o plan até a configuração AWS ser autorizada. O state, tfvars, planos, credenciais e ambiente virtual são ignorados; o lock file de providers deve ser versionado.
