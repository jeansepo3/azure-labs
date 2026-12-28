# Lab 02: Two Tier App on Azure VMs (Web + Database)

## Goal
Build a classic **two tier architecture** on Azure IaaS: a public facing web server and a private database server, separated into their own subnets and locked down with **Network Security Groups (NSGs)**.

## Architecture
```
                Internet
                   │  SSH (key auth)
                   ▼
┌──────────── vnet-lab02-west ─────────────┐
│                                          │
│  snet-web  10.0.1.0/24                   │
│  ┌──────────────┐                        │
│  │  vm-web-01   │  public IP + NSG       │
│  │  10.0.1.4    │                        │
│  └──────┬───────┘                        │
│         │ allowed: 10.0.1.0/24 only      │
│  snet-db   10.0.2.0/24                   │
│  ┌──────▼───────┐                        │
│  │  vm-db-01    │  NO public IP + NSG    │
│  │  10.0.2.4    │                        │
│  └──────────────┘                        │
└──────────────────────────────────────────┘
```

## What I built
- **Virtual network** `vnet-lab02-west` (West US 2) with two subnets: `snet-web` and `snet-db`
- **vm-web-01**: Ubuntu LTS, Standard B2ats v2, public IP, SSH key authentication
- **vm-db-01**: Ubuntu LTS, Standard B2ats v2, **private IP only** (not reachable from the internet)
- **NSG rule** on the database VM allowing inbound traffic **only from the web subnet** (`10.0.1.0/24`)
- **Auto shutdown** on the web VM at 10 PM to control cost

## Steps
1. Created resource group `rg-lab02-Nygjevie`
2. Created the VNet and both subnets
3. Generated an SSH key pair (`key-lab02`)
4. Deployed `vm-web-01` into `snet-web` with a public IP
5. Deployed `vm-db-01` into `snet-db` with no public IP
6. Added NSG rule `Allow-Web-Subnet` (priority 100) on the database NSG
7. **Tested:** SSH'd into the web VM, then pinged the database VM's private IP with 0% packet loss

## Azure CLI equivalent
```bash
RG="rg-lab02-Nygjevie"
LOCATION="westus2"
IMAGE="Canonical:ubuntu-26_04-lts:server:latest"

# Network
az group create --name $RG --location $LOCATION
az network vnet create --resource-group $RG --name vnet-lab02-west \
  --address-prefixes 10.0.0.0/16 \
  --subnet-name snet-web --subnet-prefixes 10.0.1.0/24
az network vnet subnet create --resource-group $RG --vnet-name vnet-lab02-west \
  --name snet-db --address-prefixes 10.0.2.0/24

# Web VM (public)
az vm create --resource-group $RG --name vm-web-01 --image $IMAGE \
  --size Standard_B2ats_v2 --vnet-name vnet-lab02-west --subnet snet-web \
  --admin-username azureuser --ssh-key-values ~/.ssh/key-lab02.pub
az vm auto-shutdown --resource-group $RG --name vm-web-01 --time 0600   # 10 PM PST in UTC

# Database VM (private, no public IP)
az vm create --resource-group $RG --name vm-db-01 --image $IMAGE \
  --size Standard_B2ats_v2 --vnet-name vnet-lab02-west --subnet snet-db \
  --admin-username azureuser --ssh-key-values ~/.ssh/key-lab02.pub \
  --public-ip-address "" --nsg vm-db-01-nsg

# Only the web subnet can reach the database
az network nsg rule create --resource-group $RG --nsg-name vm-db-01-nsg \
  --name Allow-Web-Subnet --priority 100 --direction Inbound --access Allow \
  --protocol '*' --source-address-prefixes 10.0.1.0/24 --destination-port-ranges '*'

# Test from your machine
ssh -i ~/.ssh/key-lab02.pem azureuser@<web-vm-public-ip>
ping -c 4 10.0.2.4     # run on vm-web-01
```

## Screenshots
**Resource map:** every resource in the lab and how they connect
![Resource visualizer](screenshots/01-resource-visualizer.png)

| Subnets | Database NSG rules |
| --- | --- |
| ![Subnets](screenshots/02-vnet-subnets.png) | ![DB NSG rules](screenshots/03-db-nsg-rules.png) |

| Web VM: public + private IP | Database VM: private IP only |
| --- | --- |
| ![Web VM network](screenshots/04-web-vm-network.png) | ![DB VM network](screenshots/05-db-vm-network.png) |

**Connectivity test:** SSH into the web VM, then ping the database VM's private IP
![SSH and ping](screenshots/06-ssh-and-ping.png)

## What I learned
- **Network segmentation:** putting tiers in separate subnets lets NSGs control exactly who talks to whom.
- **No public IP on the database** is the simplest, strongest protection it can have.
- **SSH keys over passwords:** the VMs only accept key based logins, which removes password guessing as an attack path.

## What I'd improve
- The portal's default created an **SSH rule open to `Any` source** on the database NSG. Since there is no public IP it wasn't reachable from the internet, but I'd delete it. Rule 100 already covers access from the web subnet.
- Use **Azure Bastion** instead of a public IP on the web VM for admin access.
- Deploy with **Terraform** so the whole environment can be rebuilt and torn down from code.

> Screenshots were captured during the lab. The environment has since been shut down to avoid ongoing cost.
