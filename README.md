<h1 align="center">☁️ Azure Cloud Engineering Labs</h1>

<p align="center">
  Hands on labs from my cloud engineering course: building, securing, automating and migrating infrastructure on Microsoft Azure.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Microsoft_Azure-0078D4?style=for-the-badge&logo=microsoftazure&logoColor=white" />
  <img src="https://img.shields.io/badge/Terraform-7B42BC?style=for-the-badge&logo=terraform&logoColor=white" />
  <img src="https://img.shields.io/badge/AWS-232F3E?style=for-the-badge&logo=amazonwebservices&logoColor=white" />
  <img src="https://img.shields.io/badge/Azure_CLI-0078D4?style=for-the-badge&logo=microsoftazure&logoColor=white" />
  <img src="https://img.shields.io/badge/Linux-FCC624?style=for-the-badge&logo=linux&logoColor=black" />
</p>

## 🧪 Labs

| # | Lab | What I built | Key skills |
| --- | --- | --- | --- |
| 01 | [Static Website](lab-01-webpage) | Website hosted on Azure Blob Storage | Storage accounts, static hosting |
| 02 | [Two Tier App](lab-02-2tierapp) | Web + database VMs in segmented subnets | VNets, subnets, NSGs, SSH keys |
| 03 | [Modernize to PaaS](lab03-modernize-to-sql_paas) | Replaced the database VM with Azure SQL and Key Vault | Azure SQL, Key Vault, managed identity, RBAC |
| 04 | [Infrastructure as Code](lab04-iac-terraform) | Network deployed and torn down with Terraform | Terraform, plan/apply/destroy, state |
| 05 | [Governance](lab-05-governance_&_hardening) | Policy, RBAC and budget guardrails, each tested | Azure Policy, RBAC, Cost Management |
| 06 | [AWS → Azure Migration](lab06) | Both clouds in Terraform + Azure Migrate appliance | Multi cloud, IAM, Azure Migrate, troubleshooting |

## 🗺️ The progression
```
Portal basics ──▶ Networking ──▶ PaaS + security ──▶ Infrastructure as Code ──▶ Governance ──▶ Multi cloud migration
   Lab 01          Lab 02           Lab 03                 Lab 04                 Lab 05             Lab 06
```

## 📁 Each lab includes
- **Goal** and what I built
- **Steps** plus the **Azure CLI or Terraform** to reproduce it
- **Screenshots** as evidence (subscription IDs and personal info redacted)
- **What I learned** and **what I'd improve** for production

## 🔒 A note on security
No secrets live in this repo. Terraform state, `.tfvars` and plan files are excluded with `.gitignore`, and passwords are passed in as sensitive variables. Lab environments were shut down after completion to avoid ongoing cost.

---
<p align="center">
  <a href="https://www.linkedin.com/in/nygjevie-rodriguez/"><img src="https://img.shields.io/badge/Connect_on_LinkedIn-0A66C2?style=for-the-badge&logo=linkedin&logoColor=white" /></a>
</p>
