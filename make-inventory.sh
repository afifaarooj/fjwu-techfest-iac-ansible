#!/usr/bin/env bash
# Run from the techfest-iac folder after terraform apply.
set -e
ips=$(terraform -chdir=terraform output -json web_public_ips | grep -oE '[0-9]+(\.[0-9]+){3}')
{
  echo "[web]"
  i=1
  for ip in $ips; do echo "web-$i ansible_host=$ip"; i=$((i+1)); done
  echo
  echo "[web:vars]"
  echo "ansible_user=ubuntu"
  echo "ansible_ssh_private_key_file=~/.ssh/techfest-key.pem"
  echo "ansible_ssh_common_args=-o StrictHostKeyChecking=accept-new -o UserKnownHostsFile=/dev/null"
} > ansible/inventory.ini
cat ansible/inventory.ini
