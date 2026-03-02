---
name: prd-generator
description: "Generate high-quality Product Requirements Documents (PRDs) for software systems and AI-powered features. Use when starting a new product, feature, or project. Triggers on: create PRD, write requirements, define product, new product, product spec, feature spec, requirements document."
---

# Product Requirements Document Generator

Generate comprehensive PRDs that map directly to Azure resources and implementation plans.

## When to Use

- Starting a new product or feature
- Defining scope for a sprint or milestone
- Creating a technical specification
- Mapping business requirements to Azure architecture

## PRD Structure

Generate the following sections:

### 1. Executive Summary
- Product name and one-line description
- Target users and personas
- Business objectives and success metrics (KPIs)

### 2. Problem Statement
- Current pain points
- Market opportunity
- Competitive landscape

### 3. User Stories
Format: `As a [persona], I want to [action], so that [benefit]`
- Group by epic/feature area
- Include acceptance criteria for each story
- Tag with priority: P0 (must-have), P1 (should-have), P2 (nice-to-have)

### 4. Functional Requirements
- Feature descriptions with detailed behavior
- Input/output specifications
- Edge cases and error handling
- API contracts (if applicable)

### 5. Non-Functional Requirements
- **Performance**: Response times, throughput, concurrent users
- **Scalability**: Growth projections, autoscaling needs
- **Security**: Authentication, authorization, data protection
- **Availability**: SLA targets, disaster recovery
- **Compliance**: Data residency, regulatory requirements

### 6. Azure Architecture Mapping
Map each feature to Azure resources:

| Feature | Azure Service | SKU/Tier | Justification |
|---------|--------------|----------|---------------|
| Web frontend | Static Web Apps | Free/Standard | SPA hosting with built-in auth |
| API backend | Container Apps | Consumption | Serverless scaling, cost-effective |
| Database | Cosmos DB | Serverless | Global distribution, flexible schema |
| Authentication | Entra ID | P1 | Enterprise SSO, conditional access |
| File storage | Blob Storage | Hot | Frequently accessed user uploads |
| Search | AI Search | Basic | Full-text and vector search |
| Monitoring | App Insights | Pay-as-you-go | APM and distributed tracing |

### 7. Technical Constraints
- Technology stack decisions
- Integration requirements
- Migration considerations
- Regulatory/compliance constraints

### 8. Risk Analysis
- Technical risks with mitigation strategies
- Business risks
- Dependency risks
- Timeline risks

### 9. Success Metrics
- Quantifiable KPIs
- Measurement methodology
- Review cadence

### 10. Timeline & Milestones
- Phase breakdown
- Dependencies between phases
- Go/no-go criteria for each phase

## Output

Save the PRD to `docs/prd.md` in the project root.
After generating, create GitHub Issues for each P0 user story using the `github-issue-creator` skill.
