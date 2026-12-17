---
name: index-project
description: Build, refresh or verify the Stark Garage project-state index for the current Git checkout.
---

Read `.agents/stark-garage/runtime.md` and the canonical `.agents/stark-garage/roles/indexer.md`. Run the indexer workflow with the supplied mode and paths. Check the commit and branch before indexing. Use `bash .agents/stark-garage/state-status.sh` to report freshness after writing the state. Honor read-only verify mode and report unresolved drift.
