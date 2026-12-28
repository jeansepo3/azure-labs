# Lab 05: Governance and Hardening (Policy, RBAC, Budgets)

## Goal
Put **guardrails** around an Azure environment so people can only do what they should, only deploy what's approved, and costs can't run away unnoticed.

## What I built
All scoped to resource group `g-lab05-gov-jevie`:

| Control | What it does | How I tested it |
| --- | --- | --- |
| **Azure Policy:** `Restrict-VM-Sizes` | Only approved VM sizes can be deployed | Tried a `Standard_D2s_v7` VM: **blocked** (`RequestDisallowedByPolicy`). A `Standard_B2ats_v2` VM **passed** validation. |
| **RBAC:** Reader role | A "Junior Developer" test user can view resources but not change them | Signed in as that user and tried to create a storage account: **denied** (`AuthorizationFailed`) |
| **Budget:** `Monthly-Lab-Budget` | $50/month with email alerts | Alerts at **80% of actual** spend ($40) and **100% of forecasted** spend ($50) |

## Steps
1. Created the resource group
2. Assigned the built in **"Allowed virtual machine size SKUs"** policy as `Restrict-VM-Sizes`
3. Tested with a disallowed size (blocked) and an allowed size (passed)
4. Created a test user in Microsoft Entra ID and assigned **Reader** on the resource group
5. Signed in as the test user (in an incognito window) and confirmed write actions fail
6. Created a monthly budget with actual and forecasted cost alerts

## Azure CLI equivalent
```bash
RG="g-lab05-gov-jevie"
RG_ID=$(az group show --name $RG --query id --output tsv)

# Policy: only allow approved VM sizes
POLICY=$(az policy definition list \
  --query "[?displayName=='Allowed virtual machine size SKUs'].name" --output tsv)
az policy assignment create --name Restrict-VM-Sizes --scope $RG_ID --policy $POLICY \
  --params '{"listOfAllowedSKUs": {"value": ["Standard_B2ats_v2"]}}'

# RBAC: test user with read-only access
az ad user create --display-name "Junior Developer" \
  --user-principal-name junior-dev-jevie@<tenant>.onmicrosoft.com \
  --password "<temporary-password>" --force-change-password-next-sign-in true
az role assignment create --assignee junior-dev-jevie@<tenant>.onmicrosoft.com \
  --role Reader --scope $RG_ID

# Budget: created in Cost Management (portal) with 80% actual / 100% forecast alerts
```

## Screenshots
| Policy blocks a disallowed VM size | Approved VM size passes validation |
| --- | --- |
| ![Policy blocks VM](screenshots/01-policy-blocks-vm-size.png) | ![Allowed size passes](screenshots/02-allowed-vm-size-passes.png) |

| Reader role assigned to test user | Test user denied write access |
| --- | --- |
| ![RBAC reader](screenshots/03-rbac-reader-role.png) | ![Reader denied](screenshots/04-reader-denied.png) |

**Monthly budget with alerts**
![Monthly budget](screenshots/05-monthly-budget.png)

## What I learned
- **Policy vs RBAC:** RBAC controls *who* can act. Policy controls *what* can be deployed, even by an Owner.
- **Least privilege:** Reader is the right default for people who only need visibility.
- **Forecast alerts** warn you *before* you overspend. Actual cost alerts only tell you after.
- **Always test controls** from the restricted user's point of view. A control isn't proven until it blocks something.

## What I'd improve
- Assign policies at the **subscription or management group** level so they apply everywhere, not just one resource group.
- Add more guardrails: **allowed locations**, **required tags** and **deny public IPs**.
- Connect the budget to an **action group** so alerts can trigger automation, not just emails.
- Remove the **elevated tenant level access** flagged in the portal once the lab is done.

> Screenshots were captured during the lab. The environment has since been shut down to avoid ongoing cost.
