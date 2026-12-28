# Lab 03: Modernize the Database to Azure SQL (PaaS)

## Goal
Take the two tier app from [Lab 02](../lab-02-2tierapp) and **replace the self managed database VM with Azure SQL Database**, a fully managed PaaS service. Store secrets in **Azure Key Vault** and give the web server access through a **managed identity** instead of hardcoded credentials.

## Before → After
```
BEFORE (Lab 02, IaaS)                 AFTER (Lab 03, PaaS)
┌───────────┐   ┌───────────┐         ┌───────────┐   ┌──────────────────┐
│ vm-web-01 │──▶│ vm-db-01  │         │ vm-web-01 │──▶│ Azure SQL        │
└───────────┘   │ (VM I     │         └─────┬─────┘   │ sqldb-app        │
                │  patch &  │               │         │ (Microsoft runs  │
                │  back up) │               │ managed │  patching,       │
                └───────────┘               │ identity│  backups, HA)    │
                                            ▼         └──────────────────┘
                                      ┌───────────┐
                                      │ Key Vault │  secrets, RBAC
                                      └───────────┘
```

## What I built
- **Removed** `vm-db-01`, keeping only the web tier from Lab 02
- **Azure SQL logical server** `sql-server-nygjevie` and database **`sqldb-app`** (Basic tier, West US 3, TLS 1.2 minimum)
- **Server firewall:** allowed Azure services plus my own client IP
- **Azure Key Vault** `kv-lab03-nygjevie` using the **Azure RBAC** permission model, with soft delete on
- **Role assignments** following least privilege:
  - Me: **Key Vault Administrator** (manage secrets)
  - `vm-web-01` managed identity: **Key Vault Secrets User** (read secrets only)
- **Azure Monitor** metrics to watch database DTU usage

## Steps
1. Deleted the database VM from the Lab 02 environment
2. Created the SQL server and `sqldb-app` database
3. Configured server networking and firewall rules
4. Created the Key Vault with RBAC authorization
5. Assigned myself Key Vault Administrator
6. Enabled a system assigned managed identity on `vm-web-01` and granted it Key Vault Secrets User
7. Checked DTU metrics in Azure Monitor

## Azure CLI equivalent
```bash
RG="rg-lab03-nygjevie"
LOCATION="westus3"
SQL_SERVER="sql-server-nygjevie"
KV="kv-lab03-nygjevie"

# 1. Retire the database VM from Lab 02
az vm delete --resource-group rg-lab02-Nygjevie --name vm-db-01 --yes

# 2. Azure SQL server + database
az group create --name $RG --location $LOCATION
az sql server create --resource-group $RG --name $SQL_SERVER --location $LOCATION \
  --admin-user sqladmin --admin-password "<strong-password>" \
  --minimal-tls-version 1.2
az sql db create --resource-group $RG --server $SQL_SERVER --name sqldb-app --edition Basic

# 3. Firewall: allow Azure services + my client IP
az sql server firewall-rule create --resource-group $RG --server $SQL_SERVER \
  --name AllowAzureServices --start-ip-address 0.0.0.0 --end-ip-address 0.0.0.0
az sql server firewall-rule create --resource-group $RG --server $SQL_SERVER \
  --name AllowMyIP --start-ip-address <my-ip> --end-ip-address <my-ip>

# 4. Key Vault with RBAC
az keyvault create --resource-group $RG --name $KV --location $LOCATION \
  --enable-rbac-authorization true
KV_ID=$(az keyvault show --name $KV --query id --output tsv)

# 5. Me: Key Vault Administrator
az role assignment create --role "Key Vault Administrator" \
  --assignee $(az ad signed-in-user show --query id --output tsv) --scope $KV_ID

# 6. Web VM managed identity: read-only access to secrets
az vm identity assign --resource-group rg-lab02-Nygjevie --name vm-web-01
VM_IDENTITY=$(az vm show --resource-group rg-lab02-Nygjevie --name vm-web-01 \
  --query identity.principalId --output tsv)
az role assignment create --role "Key Vault Secrets User" \
  --assignee-object-id $VM_IDENTITY --assignee-principal-type ServicePrincipal --scope $KV_ID
```

## Screenshots
| Database VM removed, web tier remains | SQL database configuration |
| --- | --- |
| ![DB VM removed](screenshots/01-db-vm-removed.png) | ![SQL config](screenshots/02-sql-database-config.png) |

| SQL database online | Key Vault |
| --- | --- |
| ![SQL overview](screenshots/03-sql-database-overview.png) | ![Key Vault](screenshots/04-key-vault.png) |

| Key Vault RBAC role assignments | DTU metrics in Azure Monitor |
| --- | --- |
| ![Key Vault RBAC](screenshots/05-key-vault-rbac.png) | ![DTU metrics](screenshots/06-sql-dtu-metrics.png) |

## What I learned
- **IaaS vs PaaS:** moving to Azure SQL hands patching, backups and high availability to Microsoft, so there's less to maintain and less to secure.
- **Managed identities** let an app authenticate to Azure services with no passwords or keys stored on the server.
- **Least privilege with RBAC:** the web VM can only *read* secrets. It can't create, change or delete them.

## What I'd improve
- Replace "Allow Azure services" with a **private endpoint**, so the database is reachable only from inside the VNet.
- Switch to **Microsoft Entra authentication** for SQL instead of a SQL admin password.
- Turn on **purge protection** in Key Vault for production use.
- Review elevated **tenant level access** flagged by the portal and remove anything not needed.

> Screenshots were captured during the lab. The environment has since been shut down to avoid ongoing cost.
