# Implementation Plan: [FEATURE]

**Branch**: `[###-feature-name]` | **Date**: [DATE] | **Spec**: [link]
**Input**: Feature specification from `/specs/[###-feature-name]/spec.md`

**Note**: This template is filled in by the `/speckit.plan` command. See `.specify/templates/commands/plan.md` for the execution workflow.

## Summary

[Extract from feature spec: primary requirement + technical approach from research]

## Technical Context

<!--
  ACTION REQUIRED: Replace the content in this section with the technical details
  for the project. The structure here is presented in advisory capacity to guide
  the iteration process.
-->

**Language/Version**: [e.g., Python 3.11, Swift 5.9, Rust 1.75 or NEEDS CLARIFICATION]  
**Primary Dependencies**: [e.g., FastAPI, UIKit, LLVM or NEEDS CLARIFICATION]  
**Storage**: [if applicable, e.g., PostgreSQL, CoreData, files or N/A]  
**Testing**: [e.g., pytest, XCTest, cargo test or NEEDS CLARIFICATION]  
**Target Platform**: [e.g., Linux server, iOS 15+, WASM or NEEDS CLARIFICATION]
**Project Type**: [single/web/mobile - determines source structure]  
**Performance Goals**: [domain-specific, e.g., 1000 req/s, 10k lines/sec, 60 fps or NEEDS CLARIFICATION]  
**Constraints**: [domain-specific, e.g., <200ms p95, <100MB memory, offline-capable or NEEDS CLARIFICATION]  
**Scale/Scope**: [domain-specific, e.g., 10k users, 1M LOC, 50 screens or NEEDS CLARIFICATION]

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

Verify compliance with [vLLM-Utils Constitution](.specify/memory/constitution.md):

- [ ] **Script-First Development**: Each utility is a standalone, executable script with shebang, `--help`, and proper exit codes
- [ ] **Infrastructure as Code**: Remote operations use Ansible with idempotent tasks and inventory files
- [ ] **Documentation & Discoverability**: Scripts are self-documenting with headers, `--help`, environment variable docs
- [ ] **Modularity & Reusability**: Scripts use functions/modules, shared code extracted to `lib/`, scripts under 300 lines
- [ ] **Testing First**: Health checks included, smoke tests documented, `--dry-run` support where applicable
- [ ] **Environment Management**: No hardcoded secrets, `.env.example` provided, environment validation
- [ ] **Error Handling**: Proper error handling (`set -euo pipefail`), actionable error messages, cleanup on failure
- [ ] **Performance**: GPU availability checked, memory requirements documented, timeout parameters included

**Complexity Justifications**: If any checks fail, document in the Complexity Tracking section below.

## Project Structure

### Documentation (this feature)

```text
specs/[###-feature]/
├── plan.md              # This file (/speckit.plan command output)
├── research.md          # Phase 0 output (/speckit.plan command)
├── data-model.md        # Phase 1 output (/speckit.plan command)
├── quickstart.md        # Phase 1 output (/speckit.plan command)
├── contracts/           # Phase 1 output (/speckit.plan command)
└── tasks.md             # Phase 2 output (/speckit.tasks command - NOT created by /speckit.plan)
```

### Source Code (repository root)
<!--
  ACTION REQUIRED: Replace the placeholder tree below with the concrete layout
  for this feature. Delete unused options and expand the chosen structure with
  real paths (e.g., apps/admin, packages/something). The delivered plan must
  not include Option labels.
-->

```text
# [REMOVE IF UNUSED] Option 1: Scripts & Utilities (DEFAULT for vllm-utils)
scripts/
├── install/
│   ├── install-vllm-server.sh
│   ├── install-vllm-client.sh
│   └── setup-gpu-drivers.sh
├── test/
│   ├── health-check.sh
│   ├── test-inference.sh
│   └── benchmark.sh
├── deploy/
│   └── restart-vllm.sh
└── lib/
    └── common.sh

ansible/
├── playbooks/
│   ├── deploy-vllm.yml
│   ├── configure-server.yml
│   └── test-cluster.yml
├── roles/
│   ├── vllm-server/
│   └── vllm-client/
├── inventory/
│   ├── production.ini
│   └── staging.ini
└── group_vars/
    └── all.yml

tests/
├── integration/
│   └── test_vllm_deployment.py
└── smoke/
    └── test_basic_inference.sh

# [REMOVE IF UNUSED] Option 2: Single project (traditional software)
src/
├── models/
├── services/
├── cli/
└── lib/

tests/
├── contract/
├── integration/
└── unit/

# [REMOVE IF UNUSED] Option 3: Web application (when "frontend" + "backend" detected)
backend/
├── src/
│   ├── models/
│   ├── services/
│   └── api/
└── tests/

frontend/
├── src/
│   ├── components/
│   ├── pages/
│   └── services/
└── tests/

# [REMOVE IF UNUSED] Option 4: Mobile + API (when "iOS/Android" detected)
api/
└── [same as backend above]

ios/ or android/
└── [platform-specific structure: feature modules, UI flows, platform tests]
```

**Structure Decision**: [Document the selected structure and reference the real
directories captured above]

## Complexity Tracking

> **Fill ONLY if Constitution Check has violations that must be justified**

| Violation | Why Needed | Simpler Alternative Rejected Because |
|-----------|------------|-------------------------------------|
| [e.g., 4th project] | [current need] | [why 3 projects insufficient] |
| [e.g., Repository pattern] | [specific problem] | [why direct DB access insufficient] |
