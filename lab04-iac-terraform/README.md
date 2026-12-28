# Lab 04: Infrastructure as Code with Terraform

## Goal
Stop clicking through the portal. Define Azure infrastructure **as code with Terraform**, deploy it, change it safely, and tear it all down with one command.

## What I built
Code in this folder:
- [`provider.tf`](provider.tf): pins the `azurerm` provider version
- [`main.tf`](main.tf): resource group, virtual network (`10.0.0.0/16`), subnet (`10.0.1.0/24`) and a network security group

| Resource | Name |
| --- | --- |
| Resource group | `rg-lab04-tf-nygjevie` (East US) |
| Virtual network | `vnet-terraform` |
| Subnet | `snet-backend` |
| Network security group | `nsg-web` |

## Workflow
```bash
terraform init                  # download the azurerm provider
terraform plan                  # preview: 3 to add
terraform apply                 # build the resource group, VNet and subnet

# Added the NSG to main.tf, then:
terraform plan -out=tfplan      # save the exact plan: 1 to add
terraform apply "tfplan"        # apply only what was reviewed

terraform destroy               # remove all 4 resources
```

## Screenshots
**First apply:** Terraform builds the resource group, VNet and subnet in dependency order
![Terraform apply](screenshots/01-terraform-apply.png)

**Debugging:** fixing HCL syntax errors (an unclosed block, then a missing newline) until the plan ran clean
![Debugging HCL errors](screenshots/02-debugging-hcl-errors.png)

**Change management:** saving a plan with `-out` and applying exactly that plan
![Plan and apply NSG](screenshots/03-plan-and-apply-nsg.png)

| Verified in the portal | Subnet created |
| --- | --- |
| ![Resource group](screenshots/04-portal-resource-group.png) | ![Subnet](screenshots/05-portal-subnet.png) |

**Teardown:** `terraform destroy` removes all 4 resources in reverse dependency order
![Terraform destroy](screenshots/06-terraform-destroy.png)

## What I learned
- **Declarative infrastructure:** I describe the end state and Terraform works out what to create, change or delete.
- **Implicit dependencies:** referencing `azurerm_resource_group.rg.name` makes Terraform build the resource group first and destroy it last.
- **Saved plans** (`plan -out`) make sure what gets applied is exactly what was reviewed. `terraform destroy` can't take a saved plan file, which I found out the hard way.
- **State matters:** Terraform tracks what it manages in a state file, which is why it knew exactly which 4 resources to destroy.

## What I'd improve
- Move hardcoded names and the region into **variables** (`variables.tf`) so the same code can deploy dev and prod.
- Store state in a **remote backend** (an Azure Storage account) instead of locally, so a team can share it safely.
- Add real **NSG rules** and run `terraform fmt` and `terraform validate` in a CI pipeline.

> Screenshots were captured during the lab. All resources were removed with `terraform destroy`.
