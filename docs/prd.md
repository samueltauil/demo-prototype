# Product Requirements Document (PRD)

## Unified Hospital Experience — End-to-End Demo

| Field | Value |
|---|---|
| **Product** | Unified Hospital Experience Demo |
| **Version** | 1.0 |
| **Status** | Draft |
| **Last Updated** | 2026-03-02 |
| **Owner** | Demo Engineering Team |

---

## 1. Executive Summary

The **Unified Hospital Experience** is a healthcare-focused, end-to-end demonstration application that showcases how siloed hospital workflows — patient tracking, café operations, kitchen logistics, visitor assistance, and operational analytics — can be unified into a single, event-driven platform built on Azure.

The demo makes value tangible through near real-time patient status updates, in-app café ordering with automatic inventory management, intelligent email notifications, AI-powered visitor chat assistance, and unified Fabric dashboards — all connected by an event-driven architecture that can run locally or on Azure.

> **All data is synthetic/demo-safe. No PHI (Protected Health Information) is used.**

---

## 2. Problem Statement

Hospital operations today are fragmented across disconnected systems:

- **Families** waiting in lobbies have no visibility into their loved one's surgery progress and must repeatedly ask staff for updates.
- **Café operations** run independently from inventory management, leading to stockouts of premade items with no automatic alerts.
- **Kitchen staff** learn about low inventory only through manual checks, causing delays in restocking.
- **Operations managers** have no unified view of patient flow, order volume, inventory health, or ticket resolution times.
- **Visitors** struggle to navigate the hospital or understand medical terminology without burdening clinical staff.

---

## 3. Product Vision

Demonstrate a **unified, event-driven hospital platform** where:

1. Every operational event (patient status change, order placed, stock adjusted) flows through a single event backbone
2. Downstream systems react automatically (tickets created, emails sent, dashboards updated)
3. Visitors and families get real-time information through intuitive UI and AI-powered chat
4. Operations teams see the full picture through unified Fabric dashboards

---

## 4. Target Users

| Persona | Role | Primary Needs |
|---|---|---|
| **Family Member** | Lobby visitor waiting for a patient | Real-time surgery status and ETA |
| **Hospital Visitor** | General visitor | Navigation help, café ordering, medical term explanations |
| **Kitchen Staff** | Café kitchen operator | Replenishment ticket visibility and management |
| **Operations Manager** | Hospital operations lead | Email alerts for low stock, subscription management |
| **Demo Presenter** | Technical demo operator | Control panel for triggers, simulators, telemetry |
| **Analyst** | Operations analyst | Fabric dashboards for patient flow, inventory, chat metrics |

---

## 5. Technology Stack

| Layer | Technology | Azure Equivalent |
|---|---|---|
| **Frontend** | Next.js (React) | Azure Static Web Apps |
| **API** | Azure Functions (Node/TypeScript) or FastAPI (Python) | Azure Functions / Container Apps |
| **Event Backbone** | In-memory event bus (local) | Azure Event Hubs |
| **Data Platform** | JSON log files (local) | Microsoft Fabric (Eventstream → Eventhouse/KQL DB → Lakehouse) |
| **AI** | Local stub / Azure AI Foundry | Azure AI Foundry model endpoint |
| **Email** | Console logger (local) | Azure Communication Services Email |
| **Chat Storage** | Local file storage | Cosmos DB with client-side encryption (Always Encrypted) |
| **Secrets** | Environment variables | Azure Key Vault |
| **Dashboards** | — | Power BI on Fabric |

**Local-first mode** is required: the system must run without Azure dependencies using in-memory event bus, local persistence, and console stubs, with identical interfaces so switching to Azure is minimal.

---

## 6. User Experiences (Application Pages)

### 6.1 Lobby — Family View

The Lobby page provides real-time patient surgery status and estimated time remaining to family members waiting in the hospital.

**Functional Requirements:**

| ID | Requirement | Acceptance Scenario |
|---|---|---|
| LOB-01 | Display patient's current surgery status and display name | *Family member views current patient status in the lobby* |
| LOB-02 | Display estimated time remaining (ETA) in minutes | *Family member views current patient status in the lobby* |
| LOB-03 | Update status within 2–5 seconds of a backend change (polling acceptable; SignalR optional) | *Patient status updates appear within 2-5 seconds* |
| LOB-04 | Handle sequential status transitions without stale data | *Multiple consecutive status transitions update in sequence* |
| LOB-05 | Display a user-friendly message for unknown patient IDs | *Lobby page handles unknown patient gracefully* |

**Validated by Gherkin Scenarios** (`patient_status.feature`):
- ✅ Family member views current patient status in the lobby
- ✅ Patient status updates appear within 2-5 seconds
- ✅ Multiple consecutive status transitions update in sequence
- ✅ Lobby page handles unknown patient gracefully

---

### 6.2 Café — Visitor Ordering

The Café page allows visitors to browse the menu, place orders, and track order status from their device.

**Functional Requirements:**

| ID | Requirement | Acceptance Scenario |
|---|---|---|
| CAF-01 | Display full café menu organized by item type (Premade / MadeToOrder) | *Visitor views the café menu* |
| CAF-02 | Show item name, type, and price for each menu item | *API returns the full café menu* |
| CAF-03 | Support adding items to cart and submitting an order | *Visitor places a simple order* |
| CAF-04 | Support multi-item orders with correct total calculation | *Visitor places an order with multiple items* |
| CAF-05 | Display order confirmation with orderId after submission | *Visitor places a simple order* |
| CAF-06 | Show order status (Placed → Preparing → Ready) | *Order status transitions from Placed to Ready* |
| CAF-07 | Update order status in near real-time on the page | *Visitor sees live order status updates* |
| CAF-08 | Expose current inventory levels via API | *API returns current inventory levels* |

**Validated by Gherkin Scenarios** (`cafe_ordering.feature`):
- ✅ Visitor views the café menu
- ✅ API returns the full café menu
- ✅ API returns current inventory levels
- ✅ Visitor places a simple order
- ✅ OrderPlaced event is emitted when an order is submitted
- ✅ Visitor places an order with multiple items
- ✅ Visitor checks order status after placing
- ✅ Order status transitions from Placed to Ready
- ✅ Visitor sees live order status updates

---

### 6.3 Kitchen Ops — Staff View

The Kitchen Ops page shows replenishment tickets auto-created by the system when stock runs low, allowing kitchen staff to manage restocking.

**Functional Requirements:**

| ID | Requirement | Acceptance Scenario |
|---|---|---|
| KIT-01 | Display all open replenishment tickets with item name, requested qty, reason, and creation time | *Kitchen staff views open replenishment tickets* |
| KIT-02 | Allow marking tickets as InProgress (optional) | *Kitchen staff marks a ticket as InProgress* |
| KIT-03 | Allow closing completed tickets | *Kitchen staff closes a completed ticket* |
| KIT-04 | Exclude closed tickets from the default view | *Closed tickets are excluded from the default open tickets view* |
| KIT-05 | Expose ticket data via API | *API returns all replenishment tickets* |

**Validated by Gherkin Scenarios** (`replenishment_tickets.feature`):
- ✅ Kitchen staff views open replenishment tickets
- ✅ API returns all replenishment tickets
- ✅ Kitchen staff marks a ticket as InProgress
- ✅ Kitchen staff closes a completed ticket
- ✅ Closed tickets are excluded from the default open tickets view

---

### 6.4 Chat — Visitor Assistant

An embedded chat widget allowing visitors to ask about hospital navigation, café options, and medical terminology, powered by a KB-first answering strategy with LLM fallback.

**Functional Requirements:**

| ID | Requirement | Acceptance Scenario |
|---|---|---|
| CHT-01 | Provide an embedded chat widget accessible from the app | *Visitor opens the chat widget and sends a message* |
| CHT-02 | Accept visitor messages and return assistant responses with metadata | *Chat API accepts a new message and returns a response* |
| CHT-03 | Maintain session context across multiple messages within a session | *Chat maintains session context across multiple messages* |
| CHT-04 | Answer navigation questions using knowledge base content | *Visitor asks for directions to various hospital locations* |
| CHT-05 | Answer café-related questions using knowledge base content | *Visitor asks about nearby café options* |
| CHT-06 | Explain medical terms with a high-level definition | *Visitor asks about a medical term and receives explanation with disclaimer* |
| CHT-07 | **Always** include a medical disclaimer for health-related answers: "I'm not a medical professional… please confirm with your care team." | *Medical term disclaimer is always present for health-related questions* |
| CHT-08 | Do **not** include medical disclaimer for non-medical questions | *Non-medical questions do not include medical disclaimer* |
| CHT-09 | Follow KB → exact cache → semantic cache → LLM answering pipeline | *Answering strategy follows KB → exact cache → semantic cache → LLM* |
| CHT-10 | Serve known answers from KB without calling LLM | *Known question is answered from knowledge base without calling LLM* |
| CHT-11 | Serve repeated exact questions from cache | *Exact cache hit avoids LLM call* |
| CHT-12 | Include response metadata (model, latencyMs, kbHit, cacheHitType, cachedTokens) | *Chat response includes performance and source metadata* |
| CHT-13 | Reject empty messages with 400 error | *Empty message is rejected* |
| CHT-14 | Handle very long messages gracefully | *Very long message is handled gracefully* |

**Validated by Gherkin Scenarios** (`chat_assistant.feature`):
- ✅ Visitor opens the chat widget and sends a message
- ✅ Chat API accepts a new message and returns a response
- ✅ Chat maintains session context across multiple messages
- ✅ Visitor asks for directions to various hospital locations
- ✅ Visitor asks about nearby café options
- ✅ Visitor asks about a medical term and receives explanation with disclaimer
- ✅ Medical term disclaimer is always present for health-related questions
- ✅ Non-medical questions do not include medical disclaimer
- ✅ Known question is answered from knowledge base without calling LLM
- ✅ Answering strategy follows KB → exact cache → semantic cache → LLM
- ✅ Exact cache hit avoids LLM call
- ✅ Chat response includes performance and source metadata
- ✅ Empty message is rejected
- ✅ Very long message is handled gracefully

---

### 6.5 Demo Control Panel — Admin View

An admin page for demo presenters to trigger events, manage simulators, and view system telemetry in real time.

**Functional Requirements:**

| ID | Requirement | Acceptance Scenario |
|---|---|---|
| ADM-01 | Trigger individual patient status changes with status and ETA | *Admin triggers a patient status change* |
| ADM-02 | Cycle through all patient status values | *Admin cycles through all patient statuses* |
| ADM-03 | Trigger inventory adjustments (delta quantity) | *Admin triggers an inventory adjustment* |
| ADM-04 | Force a low-stock condition for any item | *Admin forces a low-stock condition* |
| ADM-05 | Start/stop patient status simulator | *Admin starts the patient status simulator* / *Admin stops a running simulator* |
| ADM-06 | Start/stop order generator simulator | *Admin starts the order generator simulator* |
| ADM-07 | Run multiple simulators concurrently | *Multiple simulators can run concurrently* |
| ADM-08 | Display system telemetry: KB hit rate, cached tokens, emails sent/failed, low-stock events, tickets created | *Admin views system telemetry* |
| ADM-09 | Telemetry updates reflect real-time activity | *Telemetry reflects real-time system activity* |
| ADM-10 | Show KB hit rate vs LLM call rate | *Telemetry shows KB hit rate vs LLM call rate* |
| ADM-11 | Show email notification success/failure counts | *Telemetry shows email notification statistics* |

**Validated by Gherkin Scenarios** (`admin_control_panel.feature`):
- ✅ Admin triggers a patient status change
- ✅ Admin cycles through all patient statuses
- ✅ Admin triggers an inventory adjustment
- ✅ Admin forces a low-stock condition
- ✅ Admin starts the patient status simulator
- ✅ Admin stops a running simulator
- ✅ Admin starts the order generator simulator
- ✅ Multiple simulators can run concurrently
- ✅ Admin views system telemetry
- ✅ Telemetry reflects real-time system activity
- ✅ Telemetry shows KB hit rate vs LLM call rate
- ✅ Telemetry shows email notification statistics

---

## 7. Core System Behaviors

### 7.1 Inventory Management and Low-Stock Detection

When orders are placed, the system automatically decrements inventory for premade items and detects when stock falls below the reorder threshold.

**Functional Requirements:**

| ID | Requirement | Acceptance Scenario |
|---|---|---|
| INV-01 | Decrement inventory for premade items when an order is placed | *Placing an order decrements inventory for premade items* |
| INV-02 | Emit `InventoryAdjusted` event with delta and resulting quantity | *Placing an order decrements inventory for premade items* |
| INV-03 | Decrement each premade item independently in multi-item orders | *Ordering multiple premade items decrements each independently* |
| INV-04 | MadeToOrder items do not affect inventory | *Made-to-order items do not affect inventory* |
| INV-05 | Emit `LowStockDetected` when on-hand falls **below** the reorder threshold | *Low-stock is detected when inventory falls below threshold* |
| INV-06 | Do **not** emit low-stock when inventory remains at or above threshold | *No low-stock event when inventory remains above threshold* / *Low-stock detected at exactly threshold level* |
| INV-07 | Detect low-stock when crossing below threshold (not at threshold) | *Low-stock detected when crossing below threshold* |
| INV-08 | Support cumulative order effects triggering low-stock | *Multiple consecutive orders eventually trigger low-stock* |

**Validated by Gherkin Scenarios** (`inventory_management.feature`):
- ✅ Placing an order decrements inventory for premade items
- ✅ Ordering multiple premade items decrements each independently
- ✅ Made-to-order items do not affect inventory
- ✅ Low-stock is detected when inventory falls below threshold
- ✅ No low-stock event when inventory remains above threshold
- ✅ Low-stock detected at exactly threshold level
- ✅ Low-stock detected when crossing below threshold
- ✅ Multiple consecutive orders eventually trigger low-stock
- ✅ Inventory events are ingested by Fabric

---

### 7.2 Replenishment Ticket Auto-Creation

When a `LowStockDetected` event fires, the system automatically creates a replenishment ticket for kitchen staff.

**Functional Requirements:**

| ID | Requirement | Acceptance Scenario |
|---|---|---|
| TKT-01 | Auto-create a replenishment ticket when `LowStockDetected` fires | *Low-stock detection auto-creates a replenishment ticket* |
| TKT-02 | Ticket includes itemId, requested quantity, reason, and status "Open" | *Low-stock detection auto-creates a replenishment ticket* |
| TKT-03 | Emit `ReplenishmentTicketCreated` event with full ticket details | *ReplenishmentTicketCreated event has correct schema* |
| TKT-04 | Forward ticket events to Fabric for dashboard metrics | *Ticket creation events are ingested by Fabric for dashboard metrics* |

**Validated by Gherkin Scenarios** (`replenishment_tickets.feature`):
- ✅ Low-stock detection auto-creates a replenishment ticket
- ✅ ReplenishmentTicketCreated event has correct schema
- ✅ Ticket creation events are ingested by Fabric for dashboard metrics

---

### 7.3 Email Notifications (Low-Stock Alerts)

When low stock is detected, the system sends email notifications to subscribed recipients via Azure Communication Services Email (or console stub in local mode).

**Functional Requirements:**

| ID | Requirement | Acceptance Scenario |
|---|---|---|
| EML-01 | Look up `NotificationSubscription` records when `LowStockDetected` fires | *Low-stock detection triggers email notification to subscribed recipients* |
| EML-02 | Create `EmailNotification` record with status "Queued" | *Low-stock detection triggers email notification to subscribed recipients* |
| EML-03 | Emit `LowStockEmailNotificationQueued` event | *LowStockEmailNotificationQueued event has correct schema* |
| EML-04 | Send email via ACS Email (or local console stub) | *Low-stock detection triggers email notification to subscribed recipients* |
| EML-05 | Update notification status to "Sent" and emit `EmailSent` event | *EmailSent event is emitted after successful send* |
| EML-06 | Update status to "Failed" on send failure with error logging | *Failed email send updates status to Failed* |
| EML-07 | Skip disabled subscriptions | *Email notification is not sent to disabled subscriptions* |
| EML-08 | Email body includes: item name, on-hand qty, threshold, suggested replenish qty, kitchen ops link | *Email content includes required low-stock details* |
| EML-09 | Deduplicate: suppress duplicate emails for same item within a short window | *Duplicate low-stock events within a short window do not send duplicate emails* |
| EML-10 | Local mode logs email content to console without external calls | *Local mode logs emails to console instead of sending* |
| EML-11 | Expose subscription CRUD via API | *Operations manager views notification subscriptions* / *Operations manager creates a new notification subscription* |
| EML-12 | Support sending a test email | *Operations manager sends a test email* |

**Validated by Gherkin Scenarios** (`email_notifications.feature`):
- ✅ Low-stock detection triggers email notification to subscribed recipients
- ✅ Email notification is not sent to disabled subscriptions
- ✅ Email content includes required low-stock details
- ✅ LowStockEmailNotificationQueued event has correct schema
- ✅ EmailSent event is emitted after successful send
- ✅ Failed email send updates status to Failed
- ✅ Local mode logs emails to console instead of sending
- ✅ Operations manager views notification subscriptions
- ✅ Operations manager creates a new notification subscription
- ✅ Operations manager sends a test email
- ✅ Duplicate low-stock events within a short window do not send duplicate emails
- ✅ Email notification events are ingested by Fabric

---

### 7.4 Chat Encryption and Caching

All chat sessions must be stored with encryption, and cost must be optimized through prompt caching and optional semantic caching.

**Functional Requirements:**

| ID | Requirement | Acceptance Scenario |
|---|---|---|
| SEC-01 | Encrypt chat sessions before storage when `ENCRYPTION_MODE=client_side` | *Chat sessions are stored with encryption enabled* |
| SEC-02 | Store all messages linked to their session with full metadata | *Chat messages are associated with their session* |
| SEC-03 | Support decryption for authorized access | *Encrypted sessions can be decrypted for authorized access* |
| SEC-04 | Work without encryption in local mode (`ENCRYPTION_MODE=none`) | *Chat storage works in local mode without encryption* |
| SEC-05 | Exclude raw transcripts from dashboards; use only aggregate metrics | *Raw chat transcripts are not exposed in dashboards* |
| PCH-01 | Structure prompt with stable prefix (system instructions, tools, format examples) for prompt caching | *System prompt prefix is structured for prompt caching* |
| PCH-02 | Achieve prompt cache hits on subsequent calls within a session | *Prompt caching reduces token cost on subsequent calls* |
| PCH-03 | Capture `cachedTokens` from model response metadata into telemetry | *Cached tokens count is captured in telemetry* |
| SCH-01 | Serve semantically similar questions from cache when enabled | *Semantically similar questions return cached response when enabled* |
| SCH-02 | Respect configurable similarity threshold (`SEMANTIC_CACHE_THRESHOLD`) | *Semantic cache respects similarity threshold* |
| SCH-03 | Bypass semantic cache when `ENABLE_SEMANTIC_CACHE=false` | *Semantic cache is bypassed when disabled* |
| MET-01 | Generate a `ChatResponseMetadata` record for every chat response | *Every chat response generates a metadata record* |

**Validated by Gherkin Scenarios** (`chat_encryption_caching.feature`):
- ✅ Chat sessions are stored with encryption enabled
- ✅ Chat messages are associated with their session
- ✅ Encrypted sessions can be decrypted for authorized access
- ✅ Chat storage works in local mode without encryption
- ✅ Raw chat transcripts are not exposed in dashboards
- ✅ System prompt prefix is structured for prompt caching
- ✅ Prompt caching reduces token cost on subsequent calls
- ✅ Cached tokens count is captured in telemetry
- ✅ Semantically similar questions return cached response when enabled
- ✅ Semantic cache respects similarity threshold
- ✅ Semantic cache is bypassed when disabled
- ✅ Every chat response generates a metadata record

---

### 7.5 Self-Updating Knowledge Base

The knowledge base bootstraps with static documents and grows over time by clustering repeated visitor questions and promoting high-confidence answers.

**Functional Requirements:**

| ID | Requirement | Acceptance Scenario |
|---|---|---|
| KB-01 | Bootstrap with four documents: `hospital_navigation.md`, `visitor_faq.md`, `cafe_help.md`, `medical_terms_glossary.md` | *Knowledge base is initialized with bootstrap documents* |
| KB-02 | Index documents for retrieval (vector search or tagged lookup) | *Knowledge base is initialized with bootstrap documents* |
| KB-03 | Each `KnowledgeBaseDoc` includes version, approval status, tags | *KB documents include version and approval status* |
| KB-04 | Cluster repeated similar questions by embedding similarity | *Repeated similar questions create a KB candidate* |
| KB-05 | Create `KnowledgeBaseCandidate` when frequency ≥ N **and** confidence ≥ threshold | *Repeated similar questions create a KB candidate* |
| KB-06 | Do not create candidates below frequency threshold | *Questions below frequency threshold do not create candidates* |
| KB-07 | Do not create candidates below confidence threshold | *Low-confidence clusters do not create candidates* |
| KB-08 | Auto-promote candidates when `KB_AUTO_PROMOTE=true` (demo mode) | *Auto-promote candidate in demo mode* |
| KB-09 | Require admin approval when `KB_AUTO_PROMOTE=false` (realistic mode) | *Candidate requires admin approval in realistic mode* |
| KB-10 | Support manual admin approval of candidates | *Admin approves a KB candidate manually* |
| KB-11 | Support manual admin rejection of candidates | *Admin rejects a KB candidate* |
| KB-12 | Promoted entries reduce LLM calls for matching topics | *Promoted KB entries reduce LLM calls for that topic* |
| KB-13 | Refresh KB index immediately after promotion | *KB index refresh makes new entries immediately available* |
| KB-14 | Static KB mode (`KB_MODE=static`) disables candidate creation | *Static KB mode does not create candidates* |

**Validated by Gherkin Scenarios** (`knowledge_base.feature`):
- ✅ Knowledge base is initialized with bootstrap documents
- ✅ KB documents include version and approval status
- ✅ Repeated similar questions create a KB candidate
- ✅ Questions below frequency threshold do not create candidates
- ✅ Low-confidence clusters do not create candidates
- ✅ Auto-promote candidate in demo mode
- ✅ Candidate requires admin approval in realistic mode
- ✅ Admin approves a KB candidate manually
- ✅ Admin rejects a KB candidate
- ✅ Promoted KB entries reduce LLM calls for that topic
- ✅ KB index refresh makes new entries immediately available
- ✅ Static KB mode does not create candidates

---

## 8. Event-Driven Architecture

### 8.1 Event Backbone

The system uses a unified event backbone that operates identically in local and Azure modes.

**Functional Requirements:**

| ID | Requirement | Acceptance Scenario |
|---|---|---|
| EVT-01 | Local mode uses an in-memory event bus with no external dependencies | *Local mode uses an in-memory event bus* |
| EVT-02 | Events are delivered to all registered subscribers | *Event bus delivers events to multiple subscribers* |
| EVT-03 | Handlers only receive events they subscribed to | *Handlers only receive events they subscribed to* |
| EVT-04 | All events include `eventId` (UUID) and `timestampUtc` (ISO 8601) | *All events include required base fields* |
| EVT-05 | All 7 event types conform to their defined schemas | *Event "\<eventType\>" matches its defined schema* |
| EVT-06 | Azure mode publishes to Event Hubs | *Azure mode publishes events to Event Hubs* |
| EVT-07 | Handler code is identical between local and Azure modes | *Switching from local to Azure requires no code changes in handlers* |
| EVT-08 | Failed handlers do not block other handlers | *Failed event handler does not block other handlers* |
| EVT-09 | Events with missing required fields are rejected | *Events with invalid schema are rejected* |

**Event Types:**

| Event | Trigger | Key Fields |
|---|---|---|
| `PatientStatusUpdated` | Admin/simulator updates patient status | patientId, caseId, status, etaMinutesRemaining |
| `OrderPlaced` | Visitor submits a café order | orderId, items[{itemId, qty}], total |
| `InventoryAdjusted` | Order handler decrements stock | itemId, deltaQty, resultingOnHandQty |
| `LowStockDetected` | Inventory falls below threshold | itemId, onHandQty, threshold |
| `ReplenishmentTicketCreated` | Ticket handler reacts to low stock | ticketId, itemId, requestedQty |
| `LowStockEmailNotificationQueued` | Notification handler queues email | itemId, to, subject |
| `EmailSent` | Email sender completes delivery | notificationId, to, providerMessageId |

**Validated by Gherkin Scenarios** (`event_backbone.feature`):
- ✅ Local mode uses an in-memory event bus
- ✅ Event bus delivers events to multiple subscribers
- ✅ Handlers only receive events they subscribed to
- ✅ All events include required base fields
- ✅ Event "\<eventType\>" matches its defined schema (7 event types)
- ✅ Azure mode publishes events to Event Hubs
- ✅ Switching from local to Azure requires no code changes in handlers
- ✅ Failed event handler does not block other handlers
- ✅ Events with invalid schema are rejected

---

### 8.2 End-to-End Flows

Three primary flows chain events across the system. Each flow is validated end-to-end.

#### Flow A — Patient Status (Near Real-Time)

```
Admin/Simulator → PatientStatusUpdated → Event Backbone → API → Lobby UI (≤5s)
                                                         ↘ Fabric Dashboard
```

| Step | Action | Validated By |
|---|---|---|
| 1 | Admin/simulator publishes `PatientStatusUpdated` | *Admin triggers a patient status change* |
| 2 | Event backbone receives and distributes | *Local mode uses an in-memory event bus* |
| 3 | API read endpoint reflects latest status | *API reflects the latest patient status after update* |
| 4 | Lobby UI updates within 2–5 seconds | *Patient status updates appear within 2-5 seconds* |
| 5 | Fabric ingests event for dashboards | *Patient status events are ingested by Fabric* |

**E2E Scenario**: ✅ *Full patient status flow from admin trigger to lobby display*

#### Flow B — Order → Inventory → Ticket

```
Visitor Order → OrderPlaced → Inventory Handler → InventoryAdjusted
                                                 ↘ (if below threshold)
                                                   LowStockDetected → Ticket Handler → ReplenishmentTicketCreated
                                                                     ↘ Kitchen Ops Page
                                                                     ↘ Fabric Dashboard
```

| Step | Action | Validated By |
|---|---|---|
| 1 | Visitor places order → `OrderPlaced` emitted | *OrderPlaced event is emitted when an order is submitted* |
| 2 | Inventory handler decrements stock → `InventoryAdjusted` | *Placing an order decrements inventory for premade items* |
| 3 | If below threshold → `LowStockDetected` | *Low-stock is detected when inventory falls below threshold* |
| 4 | Ticket handler creates ticket → `ReplenishmentTicketCreated` | *Low-stock detection auto-creates a replenishment ticket* |
| 5 | Kitchen Ops page shows ticket | *Kitchen staff views open replenishment tickets* |
| 6 | Fabric ingests all events | *Inventory events are ingested by Fabric* |

**E2E Scenario**: ✅ *Full order-to-ticket flow*
**Negative E2E**: ✅ *Order for items above threshold does not trigger ticket or email*

#### Flow C — Low Stock → Email Notification

```
LowStockDetected → Notification Handler → Lookup Subscriptions
                                         → Create EmailNotification (Queued)
                                         → LowStockEmailNotificationQueued
                                         → Email Sender (ACS / Console)
                                         → EmailSent
```

| Step | Action | Validated By |
|---|---|---|
| 1 | `LowStockDetected` triggers notification handler | *Low-stock detection triggers email notification to subscribed recipients* |
| 2 | Handler looks up `NotificationSubscription` | *Email notification is not sent to disabled subscriptions* |
| 3 | Create `EmailNotification` record (Queued) | *Low-stock detection triggers email notification to subscribed recipients* |
| 4 | Emit `LowStockEmailNotificationQueued` | *LowStockEmailNotificationQueued event has correct schema* |
| 5 | Email sender sends via ACS / logs locally | *Local mode logs emails to console instead of sending* |
| 6 | Update status to Sent/Failed, emit `EmailSent` | *EmailSent event is emitted after successful send* |

**E2E Scenario**: ✅ *Full low-stock email notification flow*

#### Flow D — Chat (KB → Cache → LLM Pipeline)

```
Visitor Message → KB Retrieval → (hit?) → Return KB Answer
                               → (miss) → Exact Cache → (hit?) → Return Cached
                               → (miss) → Semantic Cache → (hit?) → Return Cached
                               → (miss) → LLM Call (with prompt caching) → Return + Store
```

| Step | Action | Validated By |
|---|---|---|
| 1 | KB retrieval (vector search / tagged lookup) | *Known question is answered from knowledge base without calling LLM* |
| 2 | If KB hit → return answer (cheap, consistent) | *Chat flow with KB hit* |
| 3 | Check exact cache | *Exact cache hit avoids LLM call* |
| 4 | Check semantic cache (if enabled) | *Semantically similar questions return cached response when enabled* |
| 5 | Call LLM with prompt caching | *Chat flow falling through to LLM* |
| 6 | Medical disclaimer on health terms | *Chat medical term explanation includes disclaimer* |

**E2E Scenarios**: ✅ *Chat flow with KB hit* / ✅ *Chat flow falling through to LLM* / ✅ *Chat medical term explanation includes disclaimer*

---

## 9. Fabric Dashboards and Analytics

### 9.1 Event Ingestion

All operational events are forwarded to Fabric via Eventstream (Azure mode) or logged to JSON (local mode).

**Functional Requirements:**

| ID | Requirement | Acceptance Scenario |
|---|---|---|
| FAB-01 | All 7 event types are captured by the Fabric ingestion layer | *All operational events are forwarded to the Fabric ingestion pipeline* |
| FAB-02 | Events maintain full schema through ingestion | *Events maintain their schema through the ingestion pipeline* |
| FAB-03 | Local mode logs events to JSON files | *Local mode logs events to JSON instead of Fabric* |

### 9.2 Dashboard Metrics

| ID | Metric | Acceptance Scenario |
|---|---|---|
| DSH-01 | Patient flow distribution by status | *Dashboard shows patient flow distribution by status* |
| DSH-02 | ETA trends over time | *Dashboard shows ETA trends over time* |
| DSH-03 | Average wait time | *Dashboard shows average wait time* |
| DSH-04 | Order volume by time period | *Dashboard shows order volume by time period* |
| DSH-05 | Current inventory levels with threshold highlighting | *Dashboard shows current inventory levels* |
| DSH-06 | Low-stock event frequency by item | *Dashboard shows low-stock event frequency* |
| DSH-07 | Ticket creation and closure rates (time-to-close) | *Dashboard shows ticket creation and closure rates* |
| DSH-08 | Chat volume and top intents | *Dashboard shows chat volume and top intents* |
| DSH-09 | KB hit rate vs LLM call rate | *Dashboard shows KB hit rate vs LLM call rate* |
| DSH-10 | Cache hit rate (exact vs semantic) | *Dashboard shows cache hit rate* |

### 9.3 Data Privacy

| ID | Requirement | Acceptance Scenario |
|---|---|---|
| PRI-01 | Raw chat transcripts excluded from Fabric unless explicitly required | *Chat transcripts are excluded from Fabric unless explicitly required* |
| PRI-02 | If chat content is stored in Fabric, workspace CMK encryption is required | *If chat content is stored in Fabric, workspace CMK encryption is required* |

**Validated by Gherkin Scenarios** (`fabric_dashboards.feature`):
- ✅ All operational events are forwarded to the Fabric ingestion pipeline
- ✅ Events maintain their schema through the ingestion pipeline
- ✅ Dashboard shows patient flow distribution by status
- ✅ Dashboard shows ETA trends over time
- ✅ Dashboard shows average wait time
- ✅ Dashboard shows order volume by time period
- ✅ Dashboard shows current inventory levels
- ✅ Dashboard shows low-stock event frequency
- ✅ Dashboard shows ticket creation and closure rates
- ✅ Dashboard shows chat volume and top intents
- ✅ Dashboard shows KB hit rate vs LLM call rate
- ✅ Dashboard shows cache hit rate
- ✅ Chat transcripts are excluded from Fabric unless explicitly required
- ✅ If chat content is stored in Fabric, workspace CMK encryption is required
- ✅ Local mode logs events to JSON instead of Fabric

---

## 10. Data Model

### 10.1 Patient/Surgery Domain

```
Patient {
  patientId: string (PK)
  displayName: string
}

SurgeryCase {
  caseId: string (PK)
  patientId: string (FK → Patient)
  status: enum [PreOp, InSurgery, InRecovery, ReadyForPickup]
  etaMinutesRemaining: number
  lastUpdatedUtc: datetime
}
```

### 10.2 Café Domain

```
MenuItem {
  itemId: string (PK)
  name: string
  type: enum [Premade, MadeToOrder]
  price: decimal
}

InventoryItem {
  itemId: string (PK, FK → MenuItem)
  onHandQty: number
  reorderThreshold: number
  lastUpdatedUtc: datetime
}

Order {
  orderId: string (PK)
  createdUtc: datetime
  items: [{itemId: string, qty: number}]
  status: enum [Placed, Preparing, Ready]
}
```

### 10.3 Operations Domain

```
ReplenishmentTicket {
  ticketId: string (PK)
  itemId: string (FK → MenuItem)
  requestedQty: number
  reason: string
  createdUtc: datetime
  status: enum [Open, InProgress, Closed]
}
```

### 10.4 Notifications Domain

```
NotificationSubscription {
  subscriptionId: string (PK)
  itemId: string (nullable, FK → MenuItem)
  category: string (nullable)
  emailTo: string
  enabled: boolean
  createdUtc: datetime
}

EmailNotification {
  notificationId: string (PK)
  itemId: string
  onHandQty: number
  threshold: number
  to: string
  subject: string
  status: enum [Queued, Sent, Failed]
  createdUtc: datetime
  sentUtc: datetime (nullable)
}
```

### 10.5 Chat & Knowledge Base Domain

```
ChatSession {
  sessionId: string (PK)
  startedUtc: datetime
  endedUtc: datetime (nullable)
  userType: string
  locale: string
  correlationId: string
}

ChatMessage {
  sessionId: string (FK → ChatSession)
  messageId: string (PK)
  role: enum [user, assistant, system]
  content: string (encrypted at rest)
  timestampUtc: datetime
  intent: string (nullable)
  confidence: number (nullable)
}

ChatResponseMetadata {
  sessionId: string (FK → ChatSession)
  messageId: string (FK → ChatMessage)
  model: string
  latencyMs: number
  kbHit: boolean
  cacheHitType: enum [none, exact, semantic]
  cachedTokens: number
}

KnowledgeBaseDoc {
  docId: string (PK)
  title: string
  content: string
  tags: string[]
  version: number
  approved: boolean
  updatedUtc: datetime
}

KnowledgeBaseCandidate {
  candidateId: string (PK)
  clusterId: string
  sampleQuestions: string[]
  proposedAnswer: string
  frequency: number
  confidence: number
  status: enum [pending, approved, rejected]
}
```

---

## 11. API Contract

### 11.1 Patient Endpoints

| Method | Path | Description | Scenarios |
|---|---|---|---|
| `GET` | `/patients/{patientId}/case` | Get current surgery case for a patient | *API reflects the latest patient status after update* |
| `POST` | `/clinic/update` | Admin/simulator triggers a status update | *PatientStatusUpdated event is emitted on admin update* |

### 11.2 Café Endpoints

| Method | Path | Description | Scenarios |
|---|---|---|---|
| `GET` | `/cafe/menu` | List all menu items | *API returns the full café menu* |
| `GET` | `/cafe/inventory` | List current inventory levels | *API returns current inventory levels* |
| `POST` | `/cafe/order` | Place a new order | *OrderPlaced event is emitted when an order is submitted* |
| `GET` | `/cafe/orders/{orderId}` | Get order status | *Visitor checks order status after placing* |

### 11.3 Kitchen Endpoints

| Method | Path | Description | Scenarios |
|---|---|---|---|
| `GET` | `/kitchen/tickets` | List replenishment tickets | *API returns all replenishment tickets* |
| `POST` | `/kitchen/tickets/{ticketId}/close` | Close a ticket (optional) | *Kitchen staff closes a completed ticket* |

### 11.4 Notification Endpoints

| Method | Path | Description | Scenarios |
|---|---|---|---|
| `GET` | `/notifications/subscriptions` | List notification subscriptions | *Operations manager views notification subscriptions* |
| `POST` | `/notifications/subscriptions` | Create/enable a subscription | *Operations manager creates a new notification subscription* |
| `POST` | `/notifications/test` | Send a test email | *Operations manager sends a test email* |
| `POST` | `/notifications/send` | (Internal) Worker-triggered send | *Low-stock detection triggers email notification* |

### 11.5 Chat Endpoint

| Method | Path | Description | Scenarios |
|---|---|---|---|
| `POST` | `/chat` | Send a message, receive assistant response + metadata | *Chat API accepts a new message and returns a response* |

### 11.6 Admin/Telemetry Endpoints

| Method | Path | Description | Scenarios |
|---|---|---|---|
| `POST` | `/admin/sim/start` | Start a simulator (patient/orders) | *Admin starts the patient status simulator* |
| `POST` | `/admin/sim/stop` | Stop a running simulator | *Admin stops a running simulator* |
| `GET` | `/admin/telemetry` | Get system telemetry metrics | *Admin views system telemetry* |

---

## 12. Configuration

The system is fully configurable via environment variables to support both local development and Azure deployment.

```bash
# Runtime mode
MODE=local|azure

# Eventing
EVENT_BACKBONE_MODE=local|eventhubs
EVENTHUB_CONNECTION_STRING=

# Fabric
FABRIC_INGESTION_MODE=local|fabric

# AI
AI_MODE=local|foundry
FOUNDRY_ENDPOINT=
FOUNDRY_API_KEY=
ENABLE_PROMPT_CACHING=true
PROMPT_CACHE_KEY=demo-healthcare-assistant

# Semantic caching (optional)
ENABLE_SEMANTIC_CACHE=false
REDIS_URL=
SEMANTIC_CACHE_THRESHOLD=0.85

# Chat storage + encryption
CHAT_STORE=local|cosmos
ENCRYPTION_MODE=none|client_side
COSMOS_ENDPOINT=
COSMOS_KEY=
KEYVAULT_URL=
KEYVAULT_KEY_ID=

# Knowledge base learning
KB_MODE=static|learning
KB_AUTO_PROMOTE=false
KB_PROMOTE_MIN_FREQUENCY=5
KB_PROMOTE_MIN_CONFIDENCE=0.8

# Email notifications (ACS)
EMAIL_MODE=local|acs
ACS_CONNECTION_STRING=
EMAIL_SENDER_ADDRESS=
LOW_STOCK_NOTIFY_DEFAULT_TO=
```

---

## 13. Non-Functional Requirements

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| NFR-01 | **Local-first**: System runs without any Azure dependencies | All scenarios pass with `MODE=local` |
| NFR-02 | **Near real-time**: UI updates within 2–5 seconds of backend changes | *Patient status updates appear within 2-5 seconds* |
| NFR-03 | **Demo-safe**: All data is synthetic, no PHI | No real patient data in any fixture or seed file |
| NFR-04 | **One-command startup**: Demo runs via a single command (or clear runbook) | `RUNBOOK.md` documents the exact steps |
| NFR-05 | **Observability**: Structured logs with correlation IDs | All logs include `eventId`, `orderId`, `sessionId` as applicable |
| NFR-06 | **Interface parity**: Switching from local to Azure requires no handler code changes | *Switching from local to Azure requires no code changes in handlers* |
| NFR-07 | **Cost optimization**: Prompt caching reduces LLM token costs | *Prompt caching reduces token cost on subsequent calls* |
| NFR-08 | **Privacy**: Chat transcripts are encrypted and excluded from analytics unless required | *Raw chat transcripts are not exposed in dashboards* |

---

## 14. Security Requirements

| ID | Requirement | Acceptance Scenario |
|---|---|---|
| SEC-01 | Chat sessions encrypted with client-side encryption (Cosmos DB Always Encrypted + Key Vault) when `ENCRYPTION_MODE=client_side` | *Chat sessions are stored with encryption enabled* |
| SEC-02 | No raw transcripts in dashboards | *Raw chat transcripts are not exposed in dashboards* |
| SEC-03 | Fabric workspace CMK encryption if chat content is stored in Fabric | *If chat content is stored in Fabric, workspace CMK encryption is required* |
| SEC-04 | Medical disclaimer on all health-related chat responses | *Medical term disclaimer is always present for health-related questions* |
| SEC-05 | No PHI in any data, seed files, or fixtures | Background conditions in all feature files use synthetic data |

---

## 15. Test Coverage Summary

### 15.1 Feature Files and Scenario Counts

| Feature File | Domain | Scenarios |
|---|---|---|
| `patient_status.feature` | Lobby / Flow A | 7 |
| `cafe_ordering.feature` | Café Ordering | 9 |
| `inventory_management.feature` | Inventory / Low-Stock | 9 |
| `replenishment_tickets.feature` | Kitchen Ops / Tickets | 8 |
| `email_notifications.feature` | Email Notifications / Flow C | 12 |
| `chat_assistant.feature` | Chat / KB-First Strategy | 14 |
| `chat_encryption_caching.feature` | Encryption / Caching | 12 |
| `knowledge_base.feature` | Self-Updating KB | 12 |
| `admin_control_panel.feature` | Admin / Demo Control | 12 |
| `fabric_dashboards.feature` | Fabric Analytics | 15 |
| `event_backbone.feature` | Event Infrastructure | 9 |
| `end_to_end_flows.feature` | Integration / E2E | 9 |
| **Total** | | **128** |

### 15.2 Tag-Based Test Execution

| Tag | Purpose | Count |
|---|---|---|
| `@smoke` | Core happy-path scenarios for quick validation | ~15 |
| `@flow-a` | Patient status flow | ~8 |
| `@flow-b` | Order → inventory → ticket flow | ~25 |
| `@flow-c` | Low-stock → email notification flow | ~12 |
| `@chat` | All chat-related scenarios | ~26 |
| `@fabric` | Fabric ingestion and dashboard scenarios | ~15 |
| `@security` | Security and privacy scenarios | ~5 |
| `@e2e` | End-to-end integration scenarios | ~9 |

---

## 16. Acceptance Criteria (Definition of Done)

### Functional

| # | Criterion | Validated By |
|---|---|---|
| 1 | Patient status updates appear in UI within ~2–5 seconds | `patient_status.feature` — 7 scenarios |
| 2 | Orders decrement inventory and can trigger low-stock | `inventory_management.feature` — 9 scenarios |
| 3 | Low-stock auto-creates a kitchen ticket | `replenishment_tickets.feature` — 8 scenarios |
| 4 | Low-stock triggers email to configured recipients (ACS or local stub) | `email_notifications.feature` — 12 scenarios |
| 5 | Fabric receives events and dashboards show operational metrics | `fabric_dashboards.feature` — 15 scenarios |
| 6 | Chat supports navigation + medical term explanations with disclaimer | `chat_assistant.feature` — 14 scenarios |
| 7 | Chat sessions stored and encrypted per `ENCRYPTION_MODE` | `chat_encryption_caching.feature` — 12 scenarios |
| 8 | KB updates over time via candidate + promotion pipeline | `knowledge_base.feature` — 12 scenarios |
| 9 | Common questions answered via KB/cache without calling LLM | `chat_assistant.feature` + `chat_encryption_caching.feature` |
| 10 | All flows work end-to-end in local mode | `end_to_end_flows.feature` — 9 scenarios |

### Non-Functional

| # | Criterion | Evidence |
|---|---|---|
| 1 | Demo runs via one command (or clear runbook) | `RUNBOOK.md` |
| 2 | No PHI, synthetic data only | All test fixtures use synthetic data |
| 3 | Documentation includes presenter-friendly demo script | `DEMO_SCRIPT.md` |

---

## 17. Repository Structure

```
/apps
  /web                        # Next.js app (Lobby, Cafe, Kitchen, Chat, Admin)
/services
  /api                        # API (Functions/FastAPI): endpoints + orchestration
  /workers                    # Event handlers (inventory, tickets, notifications, kb-updater)
  /simulator                  # Generates patient updates + orders
/knowledge_base
  hospital_navigation.md      # Directions to hospital locations
  visitor_faq.md              # Frequently asked visitor questions
  cafe_help.md                # Café-related help content
  medical_terms_glossary.md   # High-level medical term definitions + disclaimer
/infra
  /bicep (or terraform)       # IaC templates
/tests
  /e2e/features               # Gherkin feature files (128 scenarios)
  /integration                # Integration tests
  /unit                       # Unit tests
/docs
  ARCHITECTURE.md             # Diagram + component responsibilities
  EVENT_SCHEMAS.md            # Event payload definitions
  RUNBOOK.md                  # Local + Azure setup steps
  DEMO_SCRIPT.md              # Step-by-step presenter flow
  prd.md                      # This document
azure.yaml                    # Azure Developer CLI config
README.md
```

---

## 18. Implementation Priority

| Phase | Scope | Key Deliverables |
|---|---|---|
| **1** | Scaffold + Events | Repo structure, event schemas, local event bus abstraction |
| **2** | API + Storage | API endpoints with local storage, data model implementation |
| **3** | Simulators | Patient status and order generator simulators |
| **4** | UI Pages | Lobby, Café, Kitchen Ops, Chat, Admin pages |
| **5** | Workers | Inventory, ticket, and notification workers |
| **6** | Chat AI | KB-first → caches → LLM orchestration pipeline |
| **7** | Encryption | Encrypted chat storage (Cosmos + Key Vault path) |
| **8** | Azure Adapters | Event Hubs, Fabric ingestion hooks, ACS Email |
| **9** | Polish | Dashboards, runbook, demo script, final validation |

---

## Appendix A: Glossary

| Term | Definition |
|---|---|
| **ACS** | Azure Communication Services |
| **CMK** | Customer-Managed Key |
| **ETA** | Estimated Time of Arrival (minutes remaining) |
| **KB** | Knowledge Base |
| **KQL** | Kusto Query Language |
| **PHI** | Protected Health Information |
| **PRD** | Product Requirements Document |

## Appendix B: Reference Links

- [Azure Communication Services Email Quickstart](https://learn.microsoft.com/en-us/azure/communication-services/quickstarts/email/send-email)
- [Azure AI Foundry Prompt Caching](https://learn.microsoft.com/en-us/azure/foundry/openai/how-to/prompt-caching)
- [APIM Semantic Caching with Redis](https://learn.microsoft.com/en-us/azure/api-management/azure-openai-enable-semantic-caching)
- [Cosmos DB Always Encrypted](https://learn.microsoft.com/en-us/azure/cosmos-db/how-to-always-encrypted)
- [Fabric Workspace Customer-Managed Keys](https://learn.microsoft.com/en-us/fabric/security/workspace-customer-managed-keys)
