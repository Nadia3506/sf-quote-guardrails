# Quote Guardrails + Auto‑Approval (CPQ‑lite)

A portfolio‑ready Salesforce mini‑project. It demonstrates:
- **Before/after automation** using invocable Apex (discount rollup) you can call from Flow
- A simple **Approver Console (LWC)** that lists large Opportunities and lets a manager Approve/Reject (updates Description as a placeholder)
- Bulk‑safe patterns and clean project structure

> This repo avoids custom fields so it **deploys to any org**. You can later replace placeholders (e.g., `Description`) with your own custom fields and Approval Processes.

## Quick Start

```bash
# 1) Authenticate to a Dev Org (or Dev Hub for scratch)
sf org login web --alias myorg

# 2) Deploy
sf project deploy start --target-org myorg

# 3) Open
sf org open --target-org myorg
```

### Use it
- Add a few Opportunities with **Amount > 50,000** so they show up in the console
- Open the **Approver Console** from the **App Launcher → Approver Console** (Lightning App Builder: drop the `approverConsole` component onto a page)
- Click **Approve/Reject** to toggle markers in the `Description` field

### Flow hook (optional)
- Create a **Record‑Triggered Flow** on OpportunityLineItem (before/after save)
- Add an **Action** calling **`OppDiscountRollup.roll`** (pass the parent OpportunityId)
- Result: Opportunity `Description` will be updated with "Avg Discount: X%"

## What’s here

```
force-app/
  main/default/classes/
    OppDiscountRollup.cls                # invocable rollup (bulk‑safe)
    OppDiscountRollup.cls-meta.xml
    ApprovalConsoleController.cls        # LWC @AuraEnabled controller
    ApprovalConsoleController.cls-meta.xml
  main/default/lwc/approverConsole/
    approverConsole.html
    approverConsole.js
    approverConsole.js-meta.xml
config/
  project-scratch-def.json
sfdx-project.json
```

## Next Steps (make it interview‑grade)
- Replace the **Description** placeholder with a custom field `Approval_Status__c` (Picklist) and a real Approval Process
- Add a **before‑save Flow** on OLI to compute line discount and call the invocable rollup
- Extend LWC with filtering, pagination, and toast notifications
- Write **Apex tests** and include coverage in the README

## License
MIT
