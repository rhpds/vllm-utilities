# vLLM-Utils Constitution

<!--
Version Change: Initial → 1.0.0
Principles Added:
  - Script-First Development
  - Infrastructure as Code
  - Documentation & Discoverability
  - Modularity & Reusability
  - Testing First
Sections Added:
  - Core Principles (5 principles)
  - Operational Requirements
  - Development Workflow
  - Governance
Templates Requiring Updates:
  ✅ constitution.md (this file)
  ⚠ plan-template.md (needs Constitution Check alignment)
  ⚠ spec-template.md (needs requirement alignment)
  ⚠ tasks-template.md (needs task categorization for scripts/ansible)
Follow-up TODOs:
  - None (all placeholders filled)
-->

## Core Principles

### I. Script-First Development

Every utility MUST be delivered as a standalone, executable script (Bash, Python, or Ansible playbook). Scripts MUST:

- Be executable with clear shebang (`#!/usr/bin/env bash`, `#!/usr/bin/env python3`)
- Accept arguments via CLI flags with `--help` documentation
- Exit with proper status codes (0 for success, non-zero for failure)
- Output to stdout for normal operation, stderr for errors
- Be independently executable without sourcing other files (use explicit sourcing or imports)

**Rationale**: Standalone scripts enable direct execution, easy integration into CI/CD pipelines, and clear separation of concerns. Users should be able to run `./install-vllm.sh --help` and immediately understand usage.

### II. Infrastructure as Code

All vLLM deployment, configuration, and testing operations MUST use Ansible by default for remote operations. Ansible playbooks MUST:

- Use YAML syntax with clear task names
- Define idempotent tasks (safe to run multiple times)
- Support both server and client installation modes
- Use inventory files for multi-host deployments
- Include variable defaults in `group_vars/` or `host_vars/`
- Validate prerequisites before making changes

**Rationale**: Ansible ensures reproducible deployments across environments, handles SSH complexity, and provides built-in idempotency. This prevents configuration drift and enables version-controlled infrastructure.

### III. Documentation & Discoverability

Every script and playbook MUST be self-documenting:

- Include header comments explaining purpose, usage, and examples
- Provide `--help` or `-h` flag with comprehensive usage information
- Document all environment variables required
- Include inline comments for complex logic
- Maintain a top-level README.md with inventory of all utilities
- Document prerequisites (GPU drivers, podman/docker, Python versions)

**Rationale**: Self-documenting code reduces onboarding time and prevents tribal knowledge. Users should never need to read source code to understand basic usage.

### IV. Modularity & Reusability

Scripts MUST be composed of reusable functions or modules:

- Bash scripts MUST define functions for each logical operation
- Shared functions MUST be extracted to `lib/common.sh` or similar
- Ansible playbooks MUST use roles for reusable tasks
- Each script MUST have a single, clear purpose
- Avoid monolithic scripts exceeding 300 lines (refactor into modules)

**Rationale**: Modular code enables testing individual components, reduces duplication, and allows composition of complex workflows from simple building blocks.

### V. Testing First

All utilities MUST include testing capabilities:

- Scripts that deploy vLLM MUST include health checks
- Testing utilities MUST validate both server endpoints and client connectivity
- Include smoke tests for basic functionality
- Document test execution in script headers
- Use exit codes to signal test pass/fail
- Support dry-run mode (`--dry-run` or `--check`) where applicable

**Rationale**: Testing is critical for LLM infrastructure reliability. Automated tests catch configuration errors early and enable confident deployments.

## Operational Requirements

### Environment Management

- All configuration MUST use environment variables or external config files
- Secrets (API tokens, credentials) MUST NEVER be hardcoded
- Provide `.env.example` template for required variables
- Scripts MUST validate required environment variables before execution
- Support multiple environments (dev, staging, production) via inventory or environment selection

### Error Handling

- All scripts MUST implement proper error handling (`set -euo pipefail` for Bash)
- Error messages MUST be actionable and include context
- Failed operations MUST clean up partial state when possible
- Long-running operations MUST provide progress indicators
- Support verbose mode (`--verbose` or `-v`) for debugging

### Performance & Resource Constraints

- Scripts MUST respect GPU availability (check before deployment)
- Document memory requirements for different model sizes
- Include timeout parameters for long-running operations
- Support concurrent execution where safe (use locking for shared resources)
- Log resource usage for large operations

## Development Workflow

### Script Development Lifecycle

1. **Design**: Define clear purpose, inputs, outputs, and prerequisites
2. **Implement**: Write modular, documented script with error handling
3. **Test**: Validate on local and remote targets (if applicable)
4. **Document**: Update README and inline documentation
5. **Review**: Verify compliance with constitution principles
6. **Integrate**: Add to inventory and update related scripts

### Code Review Requirements

All scripts and playbooks MUST pass review for:

- Compliance with Core Principles (I-V)
- Security (no credential leaks, proper input validation)
- Portability (tested on RHEL/Rocky/Ubuntu if applicable)
- Documentation completeness
- Error handling coverage

### Version Control

- Commit atomic changes (one feature or fix per commit)
- Use descriptive commit messages (e.g., `feat: add vLLM health check script`)
- Tag releases for stable versions
- Maintain CHANGELOG.md for notable changes

## Governance

This constitution defines the foundational rules for the vllm-utils project. All scripts, playbooks, and utilities MUST comply with these principles.

### Amendment Process

Constitution amendments require:

1. Documented justification for the change
2. Impact analysis on existing scripts and workflows
3. Migration plan for non-compliant code (if breaking change)
4. Version bump per semantic versioning:
   - MAJOR: Breaking changes to principles or requirements
   - MINOR: New principles or expanded requirements
   - PATCH: Clarifications or non-breaking refinements

### Compliance Review

- All pull requests MUST verify constitution compliance
- Complexity violations MUST be explicitly justified in the plan.md
- New scripts MUST include constitution compliance checklist
- Periodic audits to identify and remediate non-compliant code

### Development Guidance

For runtime development guidance and detailed instructions on using the Specify workflow, refer to the `.specify/templates/` directory and the `.claude/commands/speckit.*.md` command files.

**Version**: 1.0.0 | **Ratified**: 2025-12-02 | **Last Amended**: 2025-12-02
