@admin
Feature: Demo Control Panel
  As a demo presenter
  I want a control panel to trigger events, run simulators, and view telemetry
  So that I can orchestrate the demo experience smoothly

  Background:
    Given the system is running in "local" mode
    And the admin opens the Demo Control Panel page

  # --- Patient Status Triggers ---

  @smoke
  Scenario: Admin triggers a patient status change
    When the admin updates patient "P-001" status to "InSurgery" with ETA 90 minutes
    Then a "PatientStatusUpdated" event is emitted
    And the Lobby page for patient "P-001" reflects the new status within 5 seconds

  Scenario: Admin cycles through all patient statuses
    When the admin triggers the following status changes for patient "P-001":
      | status         | etaMinutesRemaining |
      | PreOp          | 120                 |
      | InSurgery      | 90                  |
      | InRecovery     | 30                  |
      | ReadyForPickup | 0                   |
    Then each status change emits a "PatientStatusUpdated" event
    And the API reflects the latest status after each change

  # --- Inventory Triggers ---

  Scenario: Admin triggers an inventory adjustment
    When the admin adjusts inventory for item "M-001" by -5 units
    Then an "InventoryAdjusted" event is emitted
    And the café inventory reflects the new quantity

  Scenario: Admin forces a low-stock condition
    When the admin triggers "force low-stock" for item "M-001"
    Then the inventory for "M-001" is set below its reorder threshold
    And a "LowStockDetected" event is emitted
    And the downstream ticket and notification flows are triggered

  # --- Simulator Controls ---

  @smoke
  Scenario: Admin starts the patient status simulator
    When the admin calls "POST /admin/sim/start" with simulator type "patient"
    Then the simulator begins generating periodic "PatientStatusUpdated" events
    And the Lobby page shows live updates

  Scenario: Admin stops a running simulator
    Given the patient simulator is running
    When the admin calls "POST /admin/sim/stop" with simulator type "patient"
    Then the simulator stops generating events

  Scenario: Admin starts the order generator simulator
    When the admin calls "POST /admin/sim/start" with simulator type "orders"
    Then the simulator begins generating periodic orders
    And inventory adjustments and low-stock events fire as needed

  Scenario: Multiple simulators can run concurrently
    When the admin starts both the "patient" and "orders" simulators
    Then both simulators generate events independently
    And the system handles concurrent events without errors

  # --- Telemetry Dashboard ---

  @smoke
  Scenario: Admin views system telemetry
    When the client calls "GET /admin/telemetry"
    Then the response includes:
      | metric            | present |
      | kbHitRate         | yes     |
      | cachedTokensTotal | yes     |
      | emailsSent        | yes     |
      | emailsFailed      | yes     |
      | lowStockEvents    | yes     |
      | ticketsCreated    | yes     |

  Scenario: Telemetry reflects real-time system activity
    Given the order simulator has been running and generating events
    When the admin views the telemetry panel
    Then the low-stock events count is greater than 0
    And the tickets created count is greater than 0

  Scenario: Telemetry shows KB hit rate vs LLM call rate
    Given several chat messages have been processed
    When the admin views the telemetry panel
    Then the KB hit rate is displayed as a percentage
    And the cached tokens total reflects prompt caching savings

  Scenario: Telemetry shows email notification statistics
    Given low-stock email notifications have been sent
    When the admin views the telemetry panel
    Then the emails sent count reflects the actual notifications delivered
    And any failed emails are counted separately
