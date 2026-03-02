@fabric @dashboards
Feature: Fabric Dashboards and Analytics
  As a hospital operations analyst
  I want unified dashboards showing patient flow, inventory health, and chat metrics
  So that I can monitor operations and demonstrate the value of the unified platform

  Background:
    Given the system is running in "local" mode
    And the Fabric ingestion mode is set to "local"

  # --- Event Ingestion ---

  @smoke
  Scenario: All operational events are forwarded to the Fabric ingestion pipeline
    When the following events are emitted:
      | eventType                       |
      | PatientStatusUpdated            |
      | OrderPlaced                     |
      | InventoryAdjusted               |
      | LowStockDetected                |
      | ReplenishmentTicketCreated      |
      | LowStockEmailNotificationQueued |
      | EmailSent                       |
    Then each event is captured by the Fabric ingestion layer
    And in local mode, events are logged to a JSON file for inspection

  Scenario: Events maintain their schema through the ingestion pipeline
    When a "PatientStatusUpdated" event is ingested
    Then the ingested record includes all original fields:
      | field               |
      | eventId             |
      | timestampUtc        |
      | patientId           |
      | caseId              |
      | status              |
      | etaMinutesRemaining |

  # --- Patient Flow Dashboard Metrics ---

  @smoke
  Scenario: Dashboard shows patient flow distribution by status
    Given the following patient status events have been ingested:
      | patientId | status         |
      | P-001     | InSurgery      |
      | P-002     | InRecovery     |
      | P-003     | PreOp          |
      | P-004     | InSurgery      |
    Then the dashboard data shows:
      | status     | count |
      | PreOp      | 1     |
      | InSurgery  | 2     |
      | InRecovery | 1     |

  Scenario: Dashboard shows ETA trends over time
    Given multiple patient status events with varying ETAs have been ingested
    Then the dashboard data includes a time-series of ETA values
    And average wait time can be computed from the data

  Scenario: Dashboard shows average wait time
    Given patient status events spanning full journeys have been ingested
    Then the dashboard computes average wait time across patients
    And the metric updates as new events arrive

  # --- Order and Inventory Dashboard Metrics ---

  Scenario: Dashboard shows order volume by time period
    Given multiple "OrderPlaced" events have been ingested over a time range
    Then the dashboard data aggregates order volume by hour
    And the data can be visualized as a time-series chart

  Scenario: Dashboard shows current inventory levels
    Given "InventoryAdjusted" events have been ingested
    Then the dashboard data reflects the latest inventory levels per item
    And items below their reorder threshold are highlighted

  Scenario: Dashboard shows low-stock event frequency
    Given multiple "LowStockDetected" events have been ingested
    Then the dashboard data shows low-stock event count by item
    And the data includes a time-series of low-stock occurrences

  # --- Ticket Metrics ---

  Scenario: Dashboard shows ticket creation and closure rates
    Given "ReplenishmentTicketCreated" events have been ingested
    Then the dashboard data shows total tickets created
    And if ticket closure events exist, time-to-close metrics are computed

  # --- Chat Metrics ---

  Scenario: Dashboard shows chat volume and top intents
    Given chat response metadata has been ingested
    Then the dashboard data includes:
      | metric       |
      | total chats  |
      | top intents  |

  Scenario: Dashboard shows KB hit rate vs LLM call rate
    Given chat response metadata has been ingested
    Then the dashboard data includes KB hit rate as a percentage
    And LLM call rate as the complement

  Scenario: Dashboard shows cache hit rate
    Given chat response metadata with cache information has been ingested
    Then the dashboard data includes cache hit rate
    And distinguishes between exact and semantic cache hits

  # --- Data Privacy ---

  @security
  Scenario: Chat transcripts are excluded from Fabric unless explicitly required
    When chat events are forwarded to Fabric
    Then only aggregate metrics are included
    And raw message content is excluded from the ingested data
    And no plain-text visitor messages appear in dashboard data

  @security
  Scenario: If chat content is stored in Fabric, workspace CMK encryption is required
    Given the system is configured to store chat content in Fabric
    Then Fabric workspace customer-managed key encryption must be enabled
    And the configuration is validated at startup

  # --- Local Mode Fallback ---

  Scenario: Local mode logs events to JSON instead of Fabric
    Given the Fabric ingestion mode is set to "local"
    When operational events are emitted
    Then the events are written to a local JSON log file
    And the file can be inspected for debugging and demo purposes
