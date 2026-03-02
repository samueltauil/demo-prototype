---
name: dev-workflow
description: "Standardize the development workflow with git conventions, PR templates, issue templates, and CI/CD pipeline definitions. Use when setting up a new project, creating GitHub Actions workflows, defining branch strategies, or establishing development practices. Triggers on: setup project, dev workflow, CI/CD pipeline, GitHub Actions, branch strategy, PR template."
---

# Development Workflow Skill

Establish consistent development practices for product teams.

## Git Branch Strategy

```
main          ← production-ready code
├── develop   ← integration branch
│   ├── feature/ABC-123-user-auth    ← feature branches
│   ├── feature/ABC-124-dashboard    
│   └── bugfix/ABC-125-login-fix     
├── release/v1.0  ← release candidates
└── hotfix/critical-fix  ← emergency fixes
```

## Conventional Commits

All commits follow [Conventional Commits](https://www.conventionalcommits.org/):

```
<type>(<scope>): <description>

[optional body]

[optional footer(s)]
```

Types: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`

## GitHub Actions CI Pipeline

```yaml
name: CI
on:
  pull_request:
    branches: [main, develop]
  push:
    branches: [main, develop]

jobs:
  build-and-test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Build
        run: # build commands
      - name: Test
        run: # test commands
      - name: Lint
        run: # lint commands

  infrastructure-validate:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: azure/login@v2
        with:
          client-id: ${{ secrets.AZURE_CLIENT_ID }}
          tenant-id: ${{ secrets.AZURE_TENANT_ID }}
          subscription-id: ${{ secrets.AZURE_SUBSCRIPTION_ID }}
      - name: Validate Bicep
        run: az bicep build --file infra/main.bicep
```

## GitHub Actions CD Pipeline

```yaml
name: Deploy
on:
  push:
    branches: [main]
  workflow_dispatch:

permissions:
  id-token: write
  contents: read

jobs:
  deploy:
    runs-on: ubuntu-latest
    environment: production
    steps:
      - uses: actions/checkout@v4
      - uses: azure/login@v2
      - uses: Azure/setup-azd@v2
      - name: Deploy
        run: azd deploy --no-prompt
```

## PR Template

```markdown
## What
<!-- Brief description of changes -->

## Why
<!-- Link to issue: Fixes #123 -->

## How
<!-- Technical approach -->

## Testing
- [ ] Unit tests added/updated
- [ ] Integration tests pass

## Azure Impact
- [ ] No infrastructure changes
- [ ] Infrastructure changes validated (preflight report attached)
```
