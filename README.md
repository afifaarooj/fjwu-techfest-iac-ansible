# TechFest Website: Automated Deployment on AWS

Terraform creates the network, servers and load balancer. Ansible configures the web servers. Everything is removed with `terraform destroy`.

## Design decisions
| Topic | Choice | Reason |
|---|---|---|
| Region | ap-south-1 (Mumbai) | Close to Pakistan, so lower latency |
| VPC CIDR | 10.0.0.0/16 | Private range with room to grow |
| Subnets | 10.0.1.0/24 and 10.0.2.0/24, both public, two AZs | An ALB needs two AZs; no NAT gateway keeps cost low |
| Web server | Nginx | Lightweight and simple to configure |
| File transfer | Ansible template module over SSH | Puts each server's hostname in the page and is idempotent |
| Load balancer | AWS Application Load Balancer | Managed, with health checks |
| State | S3 bucket, private, versioned, encrypted | Safe and recoverable |
| SSH | Port 22 from my IP only | Least privilege |
| HTTP | Public on the ALB; servers accept it only from the ALB | Visitors cannot bypass the load balancer |
| Cost | t3.micro, tags, destroy after use | No idle resources |
| Extra feature | GitHub Actions: terraform validate and Ansible syntax check | Catches errors on every push |

## Secrets
The private key stays in `~/.ssh` and AWS keys stay in the AWS CLI profile. `.gitignore` blocks state files, `.terraform/`, `*.tfvars` and keys.

## Prerequisites
AWS CLI, Terraform, Ansible (on Linux), the S3 state bucket and an EC2 key pair named `techfest-key`.

## Run
In Git Bash, from this folder:

    printf 'key_name = "techfest-key"\nmy_ip = "%s/32"\n' "$(curl -s https://checkip.amazonaws.com)" > terraform/terraform.tfvars
    terraform -chdir=terraform init
    terraform -chdir=terraform apply
    bash make-inventory.sh

On the Ansible control node, inside the `ansible` folder:

    ansible -i inventory.ini web -m ping
    ansible-playbook -i inventory.ini deploy.yml
    ansible-playbook -i inventory.ini deploy.yml   # expect changed=0

Check and clean up (Git Bash):

    terraform -chdir=terraform plan      # expect no changes
    terraform -chdir=terraform destroy
