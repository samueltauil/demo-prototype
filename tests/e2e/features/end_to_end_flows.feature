@e2e @integration
Feature: End-to-End Flows
  As a demo presenter
  I want all system flows to work end-to-end seamlessly
  So that the demo tells a compelling unified hospital experience story

  Background:
    Given the system is running in "local" mode
    And all services are initialized and healthy
    And the knowledge base is loaded

  # === Flow A: Patient Status (Near Real Time) ===

  @flow-a @smoke
  Scenario: Full patient status flow from admin trigger to lobby display
    Given a patient "Jane Doe" exists with patientId "P-001" and case "SC-001"
    And the family member has the Lobby page open for patient "P-001"
    When the admin publishes a "PatientStatusUpdated" event:
      | patientId | caseId | status    | etaMinutesRemaining |
      | P-001     | SC-001 | InSurgery | 90                  |
    Then within 5 seconds the Lobby page displays status "InSurgery" and ETA 90
    And the API endpoint "GET /patients/P-001/case" returns status "InSurgery"
    And the event is captured by the Fabric ingestion layer

  # === Flow B: Order → Inventory → Ticket ===

  @flow-b @smoke
  Scenario: Full order-to-ticket flow
    Given menu item "M-001" (Turkey Sandwich, Premade) exists with inventory 4 and threshold 3
    And a notification subscription exists for item "M-001" to "ops@hospital.demo"
    When the visitor places an order for 2x "M-001"
    Then an "OrderPlaced" event is emitted
    And inventory for "M-001" decreases from 4 to 2
    And an "InventoryAdjusted" event is emitted with resultingOnHandQty 2
    And a "LowStockDetected" event is emitted with onHandQty 2 and threshold 3
    And a replenishment ticket is created for item "M-001"
    And a "ReplenishmentTicketCreated" event is emitted
    And the Kitchen Ops page shows the new ticket
    And a low-stock email notification is queued for "ops@hospital.demo"

  Scenario: Order for items above threshold does not trigger ticket or email
    Given menu item "M-004" (Coffee, Premade) exists with inventory 20 and threshold 5
    When the visitor places an order for 1x "M-004"
    Then an "OrderPlaced" event is emitted
    And inventory for "M-004" decreases to 19
    And no "LowStockDetected" event is emitted
    And no replenishment ticket is created
    And no email notification is sent

  # === Flow C: Low Stock → Email Notification ===

  @flow-c @smoke
  Scenario: Full low-stock email notification flow
    Given a notification subscription exists:
      | itemId | emailTo            | enabled |
      | M-002  | ops@hospital.demo  | true    |
    When a "LowStockDetected" event is emitted for item "M-002" with onHandQty 1 and threshold 2
    Then the notification handler creates an EmailNotification with status "Queued"
    And a "LowStockEmailNotificationQueued" event is emitted
    And the email sender processes the notification
    And the email contains item name, on-hand qty, threshold, and kitchen ops link
    And the notification status updates to "Sent"
    And an "EmailSent" event is emitted
    And the Fabric ingestion layer captures all events in the flow

  # === Flow D: Chat with KB → Cache → LLM Pipeline ===

  @chat @smoke
  Scenario: Chat flow with KB hit
    When the visitor asks "How do I get to the café?"
    Then the KB retrieval finds a matching document
    And the response is served from the knowledge base
    And no LLM call is made
    And the response metadata shows kbHit true and cacheHitType "none"

  Scenario: Chat flow falling through to LLM
    When the visitor asks an obscure question not in KB or cache
    Then the KB retrieval returns no match
    And the exact cache returns no match
    And the semantic cache returns no match (or is disabled)
    And the LLM is called with prompt caching enabled
    And the response is returned to the visitor
    And the response metadata shows kbHit false

  Scenario: Chat medical term explanation includes disclaimer
    When the visitor asks "What does 'anesthesia' mean?"
    Then the response explains anesthesia at a high level
    And the response includes the disclaimer "not a medical professional"
    And the response advises to "confirm with your care team"

  # === Combined Flows ===

  Scenario: Simulator drives multiple flows simultaneously
    When the admin starts both the "patient" and "orders" simulators
    And the simulators run for 30 seconds
    Then multiple "PatientStatusUpdated" events have been emitted
    And multiple "OrderPlaced" events have been emitted
    And inventory has been adjusted for ordered items
    And any low-stock conditions have triggered tickets and emails
    And the admin telemetry shows non-zero counts for all metrics

  Scenario: All events from all flows are captured for Fabric analytics
    Given a full demo session has been executed with all flows
    When the event log is inspected
    Then events from all 7 event types are present:
      | eventType                       |
      | PatientStatusUpdated            |
      | OrderPlaced                     |
      | InventoryAdjusted               |
      | LowStockDetected                |
      | ReplenishmentTicketCreated      |
      | LowStockEmailNotificationQueued |
      | EmailSent                       |
    And each event has a valid eventId and timestampUtc
