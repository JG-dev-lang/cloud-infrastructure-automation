# Cloud Infrastructure Automation

Projeto da disciplina Cloud Infrastructure Automation da Pos-Graduacao Impacta, ministrada pelo professor Vinicius Cavalcanti.

A infraestrutura segue a metodologia apresentada nos repositorios oficiais:

- Referencia principal: https://github.com/uid1root/clc16-network-iac
- Template complementar: https://github.com/uid1root/cloud-automation-network-iac-template

## Arquitetura

Ambiente PRD na regiao `us-east-1`, sem instancias EC2:

- VPC `joao-gabriel-tf_prd` - `172.16.0.0/16`.
- Subnet publica 1A - `172.16.1.0/24`.
- Subnet privada 1A - `172.16.10.0/24`.
- Subnet publica 1C - `172.16.2.0/24`.
- Subnet privada 1C - `172.16.20.0/24`.
- 1 Internet Gateway, 2 Elastic IPs e 2 NAT Gateways.
- 1 tabela de rotas publica, 2 privadas e 4 associacoes.
- Default Security Group restritivo.
- VPC Flow Log com destino a um bucket S3 privado.

Total Terraform: 19 recursos gerenciados.

## Estrutura

- `backend.tf`: backend S3 parcial, sem identificadores de conta.
- `providers.tf`: Terraform e AWS provider `6.72.0`.
- `variables.tf`: entradas da rede e ARN do bucket de Flow Logs.
- `main.tf`: recursos de rede, seguranca e Flow Logs.
- `outputs.tf`: identificadores relevantes da infraestrutura.
- `.github/workflows/checkov.yaml`: CI sem credenciais AWS para fmt, validate e Checkov.
- `.github/workflows/apply.yaml`: plan/apply exclusivamente manual.

## Bootstrap do bucket S3

O bucket do backend e dos Flow Logs deve ser criado antes do Terraform. Use um nome globalmente unico e configure, via AWS CLI:

1. bloqueio total de acesso publico;
2. versionamento;
3. criptografia SSE-S3 (AES256);
4. politica que negue transporte sem TLS;
5. permissoes minimas para `delivery.logs.amazonaws.com` gravar em `AWSLogs/<account-id>/` e consultar o ACL do bucket.

O state fica logicamente separado em `terraform/state/terraform.tfstate`. Os Flow Logs sao entregues sob `AWSLogs/`.

Crie localmente `backend.hcl` (arquivo ignorado pelo Git):

```hcl
bucket = "<bucket-name>"
key    = "terraform/state/terraform.tfstate"
region = "us-east-1"
```

Crie tambem `terraform.auto.tfvars` (ignorado pelo Git):

```hcl
flow_logs_bucket_arn = "arn:aws:s3:::<bucket-name>"
```

Nunca versione credenciais, arquivos `.tfstate`, planos ou valores especificos da conta.

## Validacao e implantacao local

Pre-requisitos: Git, Terraform, AWS CLI, Python e Checkov. As credenciais temporarias do AWS Academy devem existir apenas no ambiente do Codespace.

```bash
terraform fmt -check -recursive
terraform init -reconfigure -backend-config=backend.hcl
terraform validate
checkov -d . --framework terraform
terraform plan -out=tfplan
```

A aplicacao deve ocorrer somente depois da revisao e aprovacao do plano:

```bash
terraform apply tfplan
```

O arquivo `tfplan` e ignorado e deve ser removido apos o uso. `terraform destroy` nao faz parte do fluxo automatico.

## CI/CD

O workflow `Terraform security and validation` valida pull requests para `main` com `terraform fmt -check`, inicializacao sem backend, `terraform validate` e Checkov. Ele nao recebe credenciais AWS.

O workflow `Terraform plan/apply (gated)` inicia em push para `main` e por `workflow_dispatch`. Em push, somente o job Checkov e executado; o job `deploy` possui `needs: checkov` e permanece exclusivamente manual. Assim, nenhum push ou pull request executa `terraform plan`, `terraform apply` ou `terraform destroy` com credenciais AWS.

No acionamento manual, o operador informa a operacao e as quantidades esperadas de recursos a criar, alterar e destruir. O workflow interrompe se o plano real divergir dessas quantidades. Para executar `apply`, tambem e necessario selecionar `apply`, informar exatamente `APPLY` e obter a aprovacao configurada no ambiente GitHub `production`. O controle de concorrencia impede execucoes simultaneas.

Antes do primeiro uso manual, um administrador deve configurar required reviewers e limitar o ambiente `production` a branch `main`. Tambem deve cadastrar os secrets `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_SESSION_TOKEN`, `TF_STATE_BUCKET` e `FLOW_LOGS_BUCKET_ARN`. As credenciais temporarias do AWS Academy devem ser atualizadas a cada nova sessao. Nenhum valor de secret e definido por este repositorio.

## Seguranca e evidencias

- `.terraform.lock.hcl` permanece versionado.
- `backend.hcl`, `*.tfvars`, states, planos, credenciais, chaves e ambientes virtuais permanecem ignorados.
- As capturas oficiais da AWS nao sao armazenadas neste repositorio.
- Antes da publicacao, o conteudo versionado e o historico Git devem passar por auditoria de segredos.
