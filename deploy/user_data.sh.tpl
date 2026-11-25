#!/usr/bin/env bash
set -euxo pipefail
exec > >(tee /var/log/niramaya-boot.log) 2>&1

dnf install -y docker jq
systemctl enable --now docker
mkdir -p /usr/libexec/docker/cli-plugins
arch=$(uname -m)
curl -fsSL "https://github.com/docker/compose/releases/latest/download/docker-compose-linux-$arch" \
  -o /usr/libexec/docker/cli-plugins/docker-compose
chmod +x /usr/libexec/docker/cli-plugins/docker-compose

# 2 GB of RAM is tight for Postgres + Neo4j + API + web, so add swap.
if [ ! -f /swapfile ]; then
  fallocate -l 2G /swapfile
  chmod 600 /swapfile
  mkswap /swapfile
  swapon /swapfile
  echo '/swapfile none swap sw 0 0' >> /etc/fstab
fi

mkdir -p /opt/niramaya
cd /opt/niramaya

cat > docker-compose.yml <<'COMPOSE_EOF'
${compose_yml}
COMPOSE_EOF

cat > Caddyfile <<'CADDY_EOF'
${caddyfile}
CADDY_EOF

cat > deploy.sh <<'DEPLOY_EOF'
${deploy_sh}
DEPLOY_EOF
chmod +x deploy.sh

# Build .env from SSM Parameter Store.
aws ssm get-parameters-by-path --region ${region} --path ${param_path} --with-decryption \
  --query 'Parameters[].[Name,Value]' --output text |
  while IFS=$'\t' read -r name value; do
    echo "$(basename "$name")=$value"
  done > .env

cat >> .env <<ENV_EOF
SITE_HOST=${host}
ACME_EMAIL=${acme_email}
REGISTRY=${registry}
AWS_REGION=${region}
S3_BUCKET=${bucket}
DATABASE_URL=postgresql://niramaya:$(grep '^POSTGRES_PASSWORD=' .env | cut -d= -f2-)@postgres:5432/niramaya
NEO4J_URI=bolt://neo4j:7687
NEO4J_USER=neo4j
PUBLIC_URL=https://${host}
ENV_EOF
chmod 600 .env

cat > env.sh <<ENVSH_EOF
export AWS_REGION=${region}
export REGISTRY=${registry}
ENVSH_EOF

# Databases and the proxy start now. api and web start once images are pushed:
#   sudo /opt/niramaya/deploy.sh api web
docker compose up -d postgres neo4j caddy
