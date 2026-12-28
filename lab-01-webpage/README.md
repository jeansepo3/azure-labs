# Lab 01: Static Website on Azure Blob Storage

## Goal
Host a static web page on **Azure Blob Storage** using the **static website** feature, with no web server or VM to manage.

## What I built
- A **resource group** to hold the lab resources
- A **StorageV2** storage account with static website hosting turned on
- An `index.html` page uploaded to the `$web` container and served from a public endpoint

## Steps
1. Created a resource group
2. Created a general purpose v2 storage account
3. Enabled **Static website** and set `index.html` as the index document
4. Uploaded `index.html` to the `$web` container
5. Opened the primary web endpoint to confirm the site loads

## Azure CLI equivalent
```bash
# Variables
RG="a501-vdot-prd-services"
LOCATION="centralus"
STORAGE="skoolweb415"   # must be globally unique

# 1. Resource group
az group create --name $RG --location $LOCATION

# 2. Storage account
az storage account create \
  --name $STORAGE \
  --resource-group $RG \
  --location $LOCATION \
  --sku Standard_LRS \
  --kind StorageV2

# 3. Enable static website hosting
az storage blob service-properties update \
  --account-name $STORAGE \
  --static-website \
  --index-document index.html

# 4. Upload the page to the $web container
az storage blob upload \
  --account-name $STORAGE \
  --container-name '$web' \
  --file index.html \
  --name index.html \
  --content-type "text/html" \
  --auth-mode login

# 5. Get the site URL
az storage account show \
  --name $STORAGE \
  --resource-group $RG \
  --query "primaryEndpoints.web" \
  --output tsv

# 6. Clean up when finished (deletes everything in the resource group)
az group delete --name $RG --yes --no-wait
```

## Screenshots
**Storage account in the Azure portal** (StorageV2, LRS, Central US)

![Storage account overview](screenshots/01-storage-account-overview.png)

> Screenshots were captured during the lab. The environment has since been shut down to avoid ongoing cost.

## What I learned
- Blob Storage can serve static sites directly, which is cheaper and simpler than running a VM for basic pages.
- Static website content must go in the special `$web` container.
- Grouping lab resources in one resource group means a single delete cleans up everything.
