# Insurance Renewal Optimization

A Clarity smart contract for insurance renewal consultants managing policy retention workflows. Handles policy registration, pricing analysis, coverage recommendations, and policyholder decision tracking on the Stacks blockchain.

**Key Features:**
- Policy lifecycle management with expiration tracking
- Analyst-submitted renewal recommendations with risk scoring
- Policyholder-controlled acceptance decisions
- Separate data maps for policies, recommendations, and final decisions

The contract enforces role-based access: contract owners register policies and submit recommendations, while policyholders make final renewal decisions. Status flows from "active" → "under-review" → "renewed"/"expired" based on acceptance. Works well for consultants needing transparent renewal tracking without manual spreadsheet management.
