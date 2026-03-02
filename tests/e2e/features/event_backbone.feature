@events @infrastructure
Feature: Event Backbone and Local Mode
  As a developer
  I want a unified event backbone that works locally and on Azure
  So that I can develop and demo without cloud dependencies

  Background:
    Given the system is running in "local" mode

  # --- Local Event Bus ---

  @smoke
  Scenario: Local mode uses an in-memory event bus
    Given EVENT_BACKBONE_MODE is set to "local"
    When a "PatientStatusUpdated" event is published
    Then all registered handlers receive the event
    And no external Event Hub connection is required

  Scenario: Event bus delivers events to multiple subscribers
    Given a handler is registered for "OrderPlaced"
    And a second handler is registered for "OrderPlaced"
    When an "OrderPlaced" event is published
    Then both handlers receive the event

  Scenario: Handlers only receive events they subscribed to
    Given a handler is registered for "PatientStatusUpdated"
    And a handler is registered for "OrderPlaced"
    When an "OrderPlaced" event is published
    Then only the "OrderPlaced" handler receives the event
    And the "PatientStatusUpdated" handler does not receive it

  # --- Event Schema Compliance ---

  @smoke
  Scenario: All events include required base fields
    When any event is published on the event backbone
    Then the event includes a valid "eventId" (UUID format)
    And the event includes a valid "timestampUtc" (ISO 8601 format)

  Scenario Outline: Event "<eventType>" matches its defined schema
    When a "<eventType>" event is published
    Then the event payload matches the schema defined in EVENT_SCHEMAS.md

    Examples:
      | eventType                       |
      | PatientStatusUpdated            |
      | OrderPlaced                     |
      | InventoryAdjusted               |
      | LowStockDetected                |
      | ReplenishmentTicketCreated      |
      | LowStockEmailNotificationQueued |
      | EmailSent                       |

  # --- Azure Mode ---

  Scenario: Azure mode publishes events to Event Hubs
    Given EVENT_BACKBONE_MODE is set to "eventhubs"
    And a valid EVENTHUB_CONNECTION_STRING is configured
    When a "PatientStatusUpdated" event is published
    Then the event is sent to the configured Event Hub

  # --- Interface Consistency ---

  Scenario: Switching from local to Azure requires no code changes in handlers
    Given the event bus interface is identical for local and Azure modes
    When the handler code subscribes to "LowStockDetected"
    Then the same handler code works regardless of EVENT_BACKBONE_MODE setting

  # --- Error Handling ---

  Scenario: Failed event handler does not block other handlers
    Given two handlers are registered for "OrderPlaced"
    And the first handler is configured to throw an error
    When an "OrderPlaced" event is published
    Then the second handler still receives and processes the event
    And the error from the first handler is logged

  Scenario: Events with invalid schema are rejected
    When an event is published with missing required fields
    Then the event is rejected with a validation error
    And no handlers are invoked
