---
name: observability-setup
description: "Set up comprehensive observability for Azure products including Application Insights, Log Analytics, dashboards, alerts, and distributed tracing. Use when adding monitoring, setting up alerts, creating dashboards, or troubleshooting production issues. Triggers on: add monitoring, setup observability, create dashboard, configure alerts, distributed tracing."
---

# Observability Setup Skill

Configure end-to-end observability for Azure-hosted products.

## Observability Stack

```
┌─────────────────────────────────────────────────┐
│                  Azure Monitor                   │
├──────────────┬──────────────┬───────────────────┤
│ App Insights │ Log Analytics│ Azure Dashboard    │
│ (APM/Traces) │ (KQL Queries)│ (Visualization)   │
├──────────────┴──────────────┴───────────────────┤
│              Alerts & Action Groups              │
└─────────────────────────────────────────────────┘
```

## Application Instrumentation

**Node.js/TypeScript:**
```typescript
import { useAzureMonitor } from "@azure/monitor-opentelemetry";
useAzureMonitor({ azureMonitorExporterOptions: {
  connectionString: process.env.APPLICATIONINSIGHTS_CONNECTION_STRING
}});
```

**Python:**
```python
from azure.monitor.opentelemetry import configure_azure_monitor
configure_azure_monitor(connection_string=os.environ["APPLICATIONINSIGHTS_CONNECTION_STRING"])
```

**.NET:**
```csharp
builder.Services.AddOpenTelemetry().UseAzureMonitor(o => {
    o.ConnectionString = builder.Configuration["APPLICATIONINSIGHTS_CONNECTION_STRING"];
});
```

## Alerts Configuration

| Alert | Condition | Severity |
|-------|-----------|----------|
| High error rate | Failures > 5% in 5min | Sev 1 |
| Slow responses | P95 > 2s in 10min | Sev 2 |
| Resource exhaustion | CPU > 80% for 15min | Sev 2 |
| Availability drop | < 99% in 5min | Sev 1 |

## Essential KQL Queries

```kusto
// Top failing requests
requests
| where success == false
| summarize count() by name, resultCode
| top 10 by count_

// Slow dependencies
dependencies
| where duration > 1000
| summarize avg(duration), count() by target, name
| order by avg_duration desc
```
