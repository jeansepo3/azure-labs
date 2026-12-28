# Lab 06: AWS → Azure Migration with Terraform and Azure Migrate

## Goal
Migrate a **Windows Server VM from AWS to Azure**. I built both sides with **Terraform**: the AWS source environment and the Azure landing zone. Then I set up **Azure Migrate** to discover the source server.

## Architecture
```
        AWS (us-east-2)                              Azure (East US)
┌──────────────────────────────┐        ┌────────────────────────────────────────┐
│ VPC 10.0.0.0/16              │        │ rg-migrate-source                      │
│  └ subnet 10.0.1.0/24        │        │  ├ VNet 10.1.0.0/16 / snet 10.1.1.0/24 │
│     └ EC2 Windows Server     │◀───────│  ├ Azure Migrate appliance VM          │
│       2022 (source VM)       │discover│  ├ Azure Migrate project               │
│ IGW + route table            │        │  ├ Recovery Services vault             │
│ Security group               │        │  ├ Storage (replication cache)         │
│ IAM user, role, policy,      │        │  └ Log Analytics workspace             │
│ instance profile for Migrate │        │ rg-migrate-target                      │
└──────────────────────────────┘        │  └ NSG for the migrated VM             │
                                        └────────────────────────────────────────┘
```

## Code in this folder
| Folder | What it builds |
| --- | --- |
| [`aws-side/`](aws-side) | VPC, subnet, internet gateway, route table, security group, Windows Server 2022 EC2, plus a least privilege IAM role, policy, instance profile and service user for Azure Migrate |
| [`azure-side/`](azure-side) | Source and target resource groups, VNet, storage account, Log Analytics, Recovery Services vault, NSGs and the Azure Migrate appliance VM |

Passwords are passed in as **sensitive variables** (never hardcoded), and the AWS secret key output is marked `sensitive`. State files and `.tfvars` are excluded by `.gitignore`.

## Progress
| Step | Status |
| --- | --- |
| Deploy AWS source environment with Terraform | ✅ Done |
| Deploy Azure target environment with Terraform | ✅ Done |
| Create Azure Migrate project + register resource provider | ✅ Done |
| Deploy, install and register the discovery appliance | ✅ Done |
| Discovery, replication and cutover | ⏸️ Blocked by Free Trial vCPU quota (4 per region) |

## Troubleshooting highlights
I logged **26 issues** working through this lab. The most instructive:

| Problem | Root cause | Fix |
| --- | --- | --- |
| `CreateVpc` denied in us-east-1 | **Organization SCP** explicit deny. IAM permissions can't override it. | Moved to us-east-2 |
| Security group name rejected | AWS reserves the `sg-` prefix | Renamed with a naming convention |
| Recovery vault apply failed, but vault was created | Azure won't allow disabling soft delete, and a failed apply left the vault out of state | Enabled soft delete and used **`terraform import`** to bring it back under management |
| Lab VM size not available | Size blocked on Free Trial subscriptions | Picked an available 4 vCPU size that passed validation |
| Appliance installer aborted | Installer requested a Windows feature the image doesn't offer | Patched the installer script to drop only that feature |
| Appliance prerequisite check failed with 401 | Outdated configuration manager build | Installed the current build from Microsoft |
| Appliance sign in blocked (error 530035) | **Entra security defaults** block device code sign in | Temporarily disabled security defaults to register, then re-enabled |
| Replication appliance can't be deployed | Free Trial allows 4 vCPUs per region; the lab needs 8+ | Documented options: second region or pay as you go with a quota increase |

## Screenshots
**AWS plan:** VPC configuration and tags, with the region changed to `us-east-2`
![AWS Terraform plan](screenshots/01-aws-terraform-plan.png)

**AWS apply:** source environment created, with outputs for the migration
![AWS Terraform apply](screenshots/02-aws-terraform-apply.png)

## What I learned
- **One tool, two clouds:** the Terraform workflow is identical on AWS and Azure. Only the providers and resource types change.
- **IAM vs SCP:** "no identity based policy allows" means add a permission. "Explicit deny in a service control policy" means the organization blocks it.
- **A failed apply can still create resources.** Run `terraform state list` before retrying, and use `terraform import` to recover.
- **Quotas are a real design constraint.** Check vCPU limits before planning a migration.

## What I'd improve
- Restrict RDP to a single admin IP (`/32`) or use **Azure Bastion / AWS Systems Manager** instead of opening 3389 to the internet.
- Replace the long lived **IAM access key** with role based, short lived credentials.
- Turn on **EBS encryption** and avoid passing passwords through `user_data`.
- Store Terraform state in an **encrypted remote backend**.
