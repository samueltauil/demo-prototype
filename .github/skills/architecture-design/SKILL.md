---
name: architecture-design
description: "Design Azure architecture for products by mapping features to Azure resources, generating Mermaid diagrams, and producing Bicep infrastructure code. Use when designing system architecture, creating resource topology, planning Azure infrastructure, or mapping features to services. Triggers on: design architecture, plan infrastructure, Azure resources, system design, resource topology."
---

# Architecture Design Skill

Design production-ready Azure architectures by mapping product features to Azure services.

## When to Use

- Designing a new product's cloud architecture
- Adding new features that require Azure resources
- Reviewing or optimizing existing architecture
- Creating architecture decision records (ADRs)

## Architecture Design Process

### Step 1: Identify Workload Patterns

Classify the product workload:

| Pattern | Azure Services | Use When |
|---------|---------------|----------|
| **Web App** | Container Apps + Cosmos DB + Front Door | Standard web application |
| **API-first** | API Management + Container Apps + SQL | API-driven microservices |
| **Event-driven** | Functions + Event Grid + Service Bus | Async processing, integrations |
| **AI/ML** | Azure OpenAI + AI Search + Container Apps | AI-powered features |
| **Static Site** | Static Web Apps + Functions API | Marketing sites, SPAs |
| **Data Platform** | Synapse + Data Lake + Power BI | Analytics and reporting |

### Step 2: Design Resource Topology

For each feature, define:
1. **Compute**: Where does the code run?
2. **Data**: Where is data stored?
3. **Integration**: How do services communicate?
4. **Security**: How is access controlled?
5. **Observability**: How do we monitor it?

### Step 3: Generate Architecture Diagram

Create a Mermaid diagram showing resource relationships:

```mermaid
graph TB
    subgraph "Frontend"
        SWA[Static Web App]
    end
    subgraph "API Layer"
        APIM[API Management]
        CA[Container App - API]
    end
    subgraph "Data Layer"
        COSMOS[(Cosmos DB)]
        BLOB[(Blob Storage)]
        REDIS[(Redis Cache)]
    end
    subgraph "AI Services"
        AOAI[Azure OpenAI]
        SEARCH[AI Search]
    end
    subgraph "Observability"
        AI[App Insights]
        LA[Log Analytics]
    end

    SWA --> APIM
    APIM --> CA
    CA --> COSMOS
    CA --> BLOB
    CA --> REDIS
    CA --> AOAI
    CA --> SEARCH
    CA --> AI
    AI --> LA
```

### Step 4: Define Infrastructure as Code

Generate Bicep modules for each resource:

```
infra/
├── main.bicep              # Orchestrator
├── main.bicepparam         # Environment parameters
└── modules/
    ├── container-app.bicep
    ├── cosmos-db.bicep
    ├── storage.bicep
    ├── app-insights.bicep
    ├── key-vault.bicep
    └── managed-identity.bicep
```

### Step 5: Security Architecture

Apply Zero Trust principles:
- **Managed Identities** for all service-to-service auth
- **Key Vault** for all secrets and certificates
- **Private Endpoints** for data services
- **RBAC** with least-privilege roles
- **Entra ID** for user authentication

### Step 6: Cost Estimation

Provide rough cost estimates:
- Use consumption/serverless tiers for dev/test
- Right-size production SKUs
- Identify cost optimization opportunities
- Set up budget alerts

## Output Files

1. `docs/architecture.md` - Architecture decision record
2. `docs/diagrams/architecture.mmd` - Mermaid diagram
3. `infra/main.bicep` - Infrastructure template
4. `infra/modules/` - Resource modules

## Reference Architectures

When designing, reference Azure Architecture Center patterns:
- [Web App](https://learn.microsoft.com/azure/architecture/reference-architectures/app-service-web-app/basic-web-app)
- [Microservices](https://learn.microsoft.com/azure/architecture/microservices/)
- [Event-driven](https://learn.microsoft.com/azure/architecture/guide/architecture-styles/event-driven)
- [AI/ML](https://learn.microsoft.com/azure/architecture/ai-ml/)
