# Product Design Prototype — Copilot-Driven with Azure

A project structure designed for **GitHub Copilot** to guide the full lifecycle of product design, from requirements to production on Azure.

## 🏗️ How It Works

This repository uses **Copilot Custom Instructions** (`.github/copilot-instructions.md`) and **Copilot Skills** (`.github/skills/`) to create an AI-assisted product design workflow. When you use Copilot in this repo, it automatically understands:

- How to generate Product Requirements Documents
- How to map features to Azure resources
- How to write Bicep infrastructure code
- How to set up CI/CD pipelines
- How to enforce quality gates
- How to configure observability

## 📁 Project Structure

```
├── .github/
│   ├── copilot-instructions.md          # Global Copilot behavior
│   ├── skills/                          # Copilot skills (auto-discovered)
│   │   ├── prd-generator/               # Product Requirements Documents
│   │   ├── architecture-design/         # Azure architecture design
│   │   ├── azure-infra-modules/         # Bicep module generation
│   │   ├── dev-workflow/                # Git conventions & CI/CD
│   │   ├── quality-gates/              # Quality enforcement
│   │   └── observability-setup/         # Monitoring & alerts
│   └── workflows/                       # GitHub Actions pipelines
├── infra/                               # Infrastructure as Code (Bicep)
│   ├── main.bicep
│   └── modules/
├── src/
│   ├── api/                             # Backend API
│   ├── web/                             # Frontend
│   └── functions/                       # Azure Functions
├── tests/                               # Test suites
├── docs/                                # Documentation & diagrams
│   ├── prd.md                           # Product Requirements
│   └── diagrams/                        # Architecture diagrams
└── azure.yaml                           # Azure Developer CLI config
```

## 🚀 Getting Started

### 1. Design Your Product
Ask Copilot: *"Design a product for [your idea]"*

Copilot will:
1. Generate a PRD using the `prd-generator` skill
2. Create architecture diagrams using `architecture-design`
3. Map features to Azure resources
4. Generate Bicep infrastructure code

### 2. Build
Ask Copilot: *"Set up the development workflow"*

Copilot will:
1. Configure git conventions via `dev-workflow`
2. Create GitHub Actions CI/CD pipelines
3. Set up quality gates

### 3. Deploy
Ask Copilot: *"Validate and deploy to Azure"*

Copilot will:
1. Run preflight validation
2. Review what-if analysis
3. Deploy via `azd up`

### 4. Monitor
Ask Copilot: *"Set up monitoring for the product"*

Copilot will:
1. Configure Application Insights via `observability-setup`
2. Create dashboards and alerts
3. Set up distributed tracing

## 🧩 Skills from Skills Hub

This structure is inspired by and compatible with skills from the [Copilot Skills Hub](https://samueltauil.github.io/skills-hub/). You can install additional skills from the hub:

| Category | Skills Available | Purpose |
|----------|-----------------|---------|
| **Code Quality** | agentic-eval, code-refactoring, visual-inspector | Evaluate and improve code |
| **Diagrams** | azure-resource-visualizer, excalidraw-diagrams, plantuml-ascii | Visualize architecture |
| **Documentation** | co-authored-docs, meeting-minutes, ms-learn-docs | Create documentation |
| **DevOps** | appinsights-instrumentation, azure-deployment-preflight | Deploy and monitor |
| **Git** | git-commit-convention, github-issue-creator, gh-cli | Version control workflows |
| **Testing** | scoutqa-testing, playwright-testing, web-app-testing | Quality assurance |
| **Frontend** | creative-frontend, p5js-art, slack-gif | Build beautiful UIs |
| **API/Backend** | mcp-interface, nuget-manager, copilot-sdk | Backend services |

## 🔧 Built-in Copilot Skills (Session)

When using Copilot CLI, these Azure skills are also available as built-in capabilities:

- `azure-prepare` — Scaffold and prepare apps for Azure
- `azure-validate` — Pre-deployment validation
- `azure-deploy` — Execute deployments
- `azure-diagnostics` — Troubleshoot production issues
- `azure-cost-optimization` — Reduce Azure spending
- `azure-resource-visualizer` — Generate resource diagrams
- `azure-rbac` — Least-privilege role assignments
- `microsoft-foundry` — AI Foundry agents and models

## 📌 Key Principles

1. **Think in Azure resources** — Every feature maps to infrastructure
2. **Infrastructure as Code** — All resources defined in Bicep
3. **Skills-driven** — Specialized Copilot skills for each phase
4. **Quality gates** — Automated checks at every stage
5. **Observable by default** — Every service instrumented from day one
