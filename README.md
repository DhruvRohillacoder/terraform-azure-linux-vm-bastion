# Azure Linux VM Bastion Learning Project

A modular Terraform project for a small Ubuntu 24.04 LTS learning VM in Azure. It uses the AzureRM provider `~> 4.0`, SSH public-key authentication only, and a network security group (NSG) that permits SSH only from a trusted source CIDR. The `Standard_B1s` default is chosen for learning workloads; it is not a promise of zero cost.

## Architecture

```text
Your trusted public IP/CIDR
            │ TCP/22 only
            ▼
┌──────────────────── Azure resource group ────────────────────┐
│  VNet: 10.0.0.0/16                                            │
│  ┌─────────────────────────────────────────────────────────┐ │
│  │ Subnet: 10.0.1.0/24                                    │ │
│  │ NSG: allow SSH only from admin_source_cidr              │ │
│  │                                                         │ │
│  │ Standard_B1s Linux VM (Ubuntu Server 24.04 LTS)         │ │
│  │  ├─ Static Standard public IP                           │ │
│  │  ├─ NIC                                                 │ │
│  │  ├─ SSH public key authentication; password auth off     │ │
│  │  └─ 30 GiB Standard_LRS OS disk                         │ │
│  └─────────────────────────────────────────────────────────┘ │
└───────────────────────────────────────────────────────────────┘

Terraform modules:
  modules/network  -> VNet, subnet, SSH-restrictive NSG, association
  modules/linux_vm -> public IP, NIC, Ubuntu VM, OS disk
```

This is a **single Linux VM used as a basic SSH jump/bastion host**, not Azure's managed Azure Bastion service. A managed Bastion resource is intentionally omitted because it has separate hourly and data-processing charges. The VM's public IP is reachable only over SSH from the configured trusted CIDR; no HTTP rule is opened.

## Prerequisites

- Terraform CLI `>= 1.5.0`.
- Azure CLI and an Azure subscription with permission to create resource groups, VNets, subnets, NSGs, public IPs, NICs, and VMs.
- An SSH key pair. Generate one if needed:

  ```bash
  ssh-keygen -t ed25519 -C "azure-learning-vm"
  ```

- A stable public source IP/CIDR for SSH access.

Authenticate and select the target subscription:

```bash
az login
az account set --subscription "<subscription-id-or-name>"
export ARM_SUBSCRIPTION_ID="<subscription-id>"
```

For automation, use an AzureRM-supported workload identity/service principal with least privilege; do not commit credentials.

## Configure

Copy the example variables file and edit it locally:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Set `admin_ssh_public_key` to the contents of your **public** key, for example:

```bash
cat ~/.ssh/id_ed25519.pub
```

Set `admin_source_cidr` to your public IP in CIDR form (commonly `203.0.113.25/32`, replaced with your actual IP). The configuration rejects `0.0.0.0/0`. Never put your private key (`id_ed25519`) in Terraform variables or source control. The example uses documentation-only placeholder values and cannot be deployed unchanged.

Review `location`, `resource_group_name`, and `vm_size`. `Standard_B1s` availability varies by region and subscription offer; select another eligible size only if needed.

## Format, validate, plan, and apply

```bash
terraform init
terraform fmt -recursive -check
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
```

Inspect the plan before applying. Terraform outputs the VM name, public IP, NSG ID, resource group, and an SSH command template. If Terraform reports that the requested VM size or image SKU is unavailable in the selected region, choose a supported region/size/image and review any pricing impact before retrying.

## Connect over SSH

Use the output command or connect directly:

```bash
terraform output -raw ssh_command
ssh -i ~/.ssh/id_ed25519 "$(terraform output -raw vm_public_ip)" -l "$(terraform output -raw admin_username)"
```

The `admin_source_cidr` must match the public IP from which you connect. If your ISP changes your address, update `terraform.tfvars`, run a new plan, and apply the NSG change. Keep SSH private-key permissions restricted (`chmod 600 ~/.ssh/id_ed25519`).

## Cost-saving and free-tier notes

- `Standard_B1s` has historically been included in some Azure free-account VM-hour offers, but eligibility, duration, regions, quotas, and eligible SKUs depend on your account and may change. Check the current Azure free account offer and regional pricing before deployment.
- Compute hours are only one part of the bill. A managed OS disk and Standard public IPv4 address can incur separate charges; bandwidth, snapshots, monitoring, and taxes may also cost money. Confirm the current pricing for your region and account.
- Stop or deallocate the VM when you are not learning. Deallocation stops VM compute billing, but attached disks, the public IP, and other resources may continue to incur charges.
- Destroy the stack when finished if you do not need its data or configuration. Review the destroy plan first.
- Set an Azure budget/cost alert before experimenting. This project intentionally creates no managed Bastion, load balancer, NAT Gateway, or extra disks.

## Outputs

- `resource_group_name`
- `vm_name`
- `vm_public_ip`
- `ssh_command`
- `network_security_group_id`

## Cleanup

Check the selected subscription and review what will be removed:

```bash
az account show --query '{subscription:name,id:id}' --output table
terraform plan -destroy
terraform destroy
```

After confirming resource deletion, remove local generated files if desired (keep `.terraform.lock.hcl` under version control):

```bash
rm -rf .terraform
rm -f terraform.tfstate terraform.tfstate.backup tfplan
```

Deleting the resource group manually in Azure Portal while Terraform still tracks it can leave stale state; prefer `terraform destroy` from the directory and state used for deployment.

## Security and operations

- SSH ingress is restricted to `admin_source_cidr`, and the VM disables password authentication. Do not widen the rule to the entire internet.
- The VM receives a public IP; the NSG is the inbound control. Avoid adding broad inbound rules.
- Terraform state can contain infrastructure metadata. The default local backend is for learning only; use a secured remote backend for collaborative or production workloads.
- `terraform.tfvars`, state, plans, and private SSH keys must remain out of Git. `.gitignore` excludes local state and variables; the example file contains placeholders only.
- This project is a learning baseline, not a production bastion design. Production environments should consider Azure Bastion, just-in-time access, private connectivity, monitoring, patching, backups, and policy controls.
