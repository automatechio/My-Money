# Rasīd project instructions

Read this file at the start of each task, including when the user says “next”. Start with the Current section of [Docs/PROGRESS.md](Docs/PROGRESS.md). Read the named ticket only in [the build plan](Docs/05-build-plan.md), its direct code dependencies, and the referenced specification sections. Inspect the working tree before edits. Expand the reading scope if evidence conflicts or a shared contract changes.

Work one ticket at a time. Before editing, identify the affected files, approach and tests. Respect local user changes. Write and run ticket tests, run the full Flutter suite and analyzer, then update Current with the next ticket and its starting references. Check the milestone gate at the end of a milestone. Follow the user's manual push workflow.

At the end of each task, briefly explain what the next ticket will implement and test.

Always preserve integer piastres, integer basis points, signed ledger entries, atomic writes and offline privacy. Domain engines are pure Dart. Use centralized strings and tokens, RTL-safe layouts and repository contracts.

The numbered rules previously in this file are maintained in [the agent reference](Docs/08-agent-reference.md). They still apply. Look up sections 3 and 16 for financial logic, 5 for dependencies, 7 to 9 for UI, and 10 to 15 for workflow, acceptance and reporting. Existing references to AGENTS sections use those same numbers. The schema authority is [the data model](Docs/03-data-model.md).
