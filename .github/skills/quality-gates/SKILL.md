---
name: quality-gates
description: "Define and enforce quality gates across the product lifecycle — code quality, security scanning, performance benchmarks, and deployment readiness. Use when setting up quality standards, defining Definition of Done, or creating validation checklists. Triggers on: quality gate, definition of done, code review checklist, security scan, performance benchmark."
---

# Quality Gates Skill

Enforce quality at every stage of the product lifecycle.

## Quality Gate Matrix

### Gate 1: Code Quality (Pre-PR)
- [ ] Linting passes with zero warnings
- [ ] Unit test coverage ≥ 80% for new code
- [ ] No hardcoded secrets or credentials
- [ ] Conventional commit messages used
- [ ] Self-review completed

### Gate 2: PR Review (Pre-Merge)
- [ ] At least 1 approving review
- [ ] All CI checks pass
- [ ] No unresolved review comments
- [ ] Documentation updated if applicable
- [ ] Azure infrastructure changes validated (preflight)

### Gate 3: Security (Continuous)
- [ ] Dependency vulnerability scan clean
- [ ] No secrets in codebase
- [ ] RBAC follows least-privilege
- [ ] Managed identities used (no stored secrets)
- [ ] Key Vault for sensitive configuration

### Gate 4: Deployment Readiness (Pre-Deploy)
- [ ] Infrastructure preflight validation passes
- [ ] What-if shows expected changes only
- [ ] Health endpoints configured
- [ ] Monitoring alerts configured
- [ ] Rollback procedure documented

### Gate 5: Production (Post-Deploy)
- [ ] Health probes responding
- [ ] App Insights receiving telemetry
- [ ] Error rate below threshold
- [ ] Response times within SLA
- [ ] Smoke tests passing

## Automated Quality via Agentic Eval

1. **Generate** → Copilot writes the code
2. **Evaluate** → Run linters, tests, scans
3. **Critique** → Identify issues
4. **Optimize** → Refine based on feedback
5. **Validate** → Confirm all gates pass

## Metrics

| Metric | Target | Tool |
|--------|--------|------|
| Build success rate | > 95% | GitHub Actions |
| Test coverage | > 80% | Jest/pytest |
| Deployment frequency | Daily | Azure DevOps |
| Mean time to recovery | < 1 hour | App Insights |
| Error rate | < 0.1% | App Insights |
| P95 response time | < 500ms | App Insights |
