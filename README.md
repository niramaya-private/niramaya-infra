# niramaya-infra

Terraform for the Niramaya demo on AWS. One small EC2 host runs everything in docker compose.

## What it creates
- EC2 (Amazon Linux 2023, arm64 `t4g.small`, ap-south-1), Elastic IP, 30 GB gp3 volume, 2 GB swap
- Caddy with automatic HTTPS on `<ip>.sslip.io` (no domain needed)
- Postgres + pgvector and Neo4j in containers on the host
- S3 bucket for files, two ECR repos (api, web), SSM Parameter Store secrets
- IAM role for the host, SSM Session Manager access, no SSH port

## Cost
`t3.micro` is the free tier instance but has 1 GB of RAM and cannot run Postgres and Neo4j together. `t4g.small` costs roughly 12 to 15 USD per month. Stop the instance when not demoing. Check your account's free plan credits.

## Use
```
aws login
cp terraform.tfvars.example terraform.tfvars   # set acme_email
terraform init
terraform plan -out plan.out
terraform apply plan.out
```
Then push images to ECR and run `sudo /opt/niramaya/deploy.sh api web` on the host through `aws ssm start-session` (see `terraform output ssm_shell`). Set real keys with `aws ssm put-parameter --overwrite` for `/niramaya/OPENROUTER_API_KEY` (chat, OCR and embeddings; optional `OPENROUTER_MODEL`, `OPENROUTER_OCR_MODEL`, `OPENROUTER_EMBED_MODEL`), `/niramaya/SARVAM_API_KEY` and `/niramaya/TELEGRAM_BOT_TOKEN`.

State is local and contains generated secrets. Do not commit it.
