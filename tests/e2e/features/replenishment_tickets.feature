@flow-b @kitchen @tickets
Feature: Replenishment Ticket Creation and Kitchen Operations
  As a kitchen operations staff member
  I want replenishment tickets to be auto-created when stock is low
  So that I know what items need to be restocked without manual monitoring

  Background:
    Given the system is running in "local" mode
    And the following menu items exist:
      | itemId | name            |
      | M-001  | Turkey Sandwich |
      | M-002  | Caesar Salad    |

  # --- Automatic Ticket Creation ---

  @smoke
  Scenario: Low-stock detection auto-creates a replenishment ticket
    When a "LowStockDetected" event is emitted for item "M-001" with onHandQty 2 and threshold 3
    Then a replenishment ticket is created with:
      | field        | value             |
      | itemId       | M-001             |
      | reason       | Low stock detected |
      | status       | Open              |
    And the ticket includes a "requestedQty" greater than 0
    And a "ReplenishmentTicketCreated" event is emitted with the ticket details

  Scenario: ReplenishmentTicketCreated event has correct schema
    When a replenishment ticket is created for item "M-002"
    Then the "ReplenishmentTicketCreated" event contains:
      | field        | present |
      | eventId      | yes     |
      | timestampUtc | yes     |
      | ticketId     | yes     |
      | itemId       | yes     |
      | requestedQty | yes     |

  # --- Kitchen Ops View ---

  @smoke
  Scenario: Kitchen staff views open replenishment tickets
    Given replenishment tickets exist:
      | ticketId | itemId | requestedQty | status |
      | TK-001   | M-001  | 10           | Open   |
      | TK-002   | M-002  | 5            | Open   |
    When the kitchen staff opens the Kitchen Ops page
    Then the page displays 2 open tickets
    And each ticket shows item name, requested quantity, reason, and creation time

  Scenario: API returns all replenishment tickets
    Given replenishment tickets exist for items "M-001" and "M-002"
    When the client calls "GET /kitchen/tickets"
    Then the response contains all existing tickets
    And each ticket includes "ticketId", "itemId", "requestedQty", "reason", "createdUtc", and "status"

  # --- Ticket Lifecycle (Optional) ---

  Scenario: Kitchen staff marks a ticket as InProgress
    Given a replenishment ticket "TK-001" exists with status "Open"
    When the kitchen staff marks ticket "TK-001" as "InProgress"
    Then the ticket status updates to "InProgress"

  Scenario: Kitchen staff closes a completed ticket
    Given a replenishment ticket "TK-001" exists with status "InProgress"
    When the kitchen staff calls "POST /kitchen/tickets/TK-001/close"
    Then the ticket status updates to "Closed"
    And a timestamp is recorded for the closure

  Scenario: Closed tickets are excluded from the default open tickets view
    Given replenishment tickets exist:
      | ticketId | status     |
      | TK-001   | Closed     |
      | TK-002   | Open       |
      | TK-003   | InProgress |
    When the kitchen staff opens the Kitchen Ops page
    Then the page displays 2 tickets (excluding closed ones)

  @fabric
  Scenario: Ticket creation events are ingested by Fabric for dashboard metrics
    When a "ReplenishmentTicketCreated" event is emitted
    Then the event is forwarded to the Fabric ingestion endpoint
    And the ticket count metric updates in the Fabric dashboard
