@flow-a @patient @lobby
Feature: Patient Status Near Real-Time Updates
  As a family member waiting in the hospital lobby
  I want to see my loved one's current surgery status and estimated time remaining
  So that I stay informed without having to ask staff repeatedly

  Background:
    Given the system is running in "local" mode
    And a patient "Jane Doe" exists with patientId "P-001"
    And a surgery case "SC-001" exists for patient "P-001" with status "PreOp" and ETA 120 minutes

  # --- Flow A: Patient status (near real time) ---

  @smoke
  Scenario: Family member views current patient status in the lobby
    When the family member opens the Lobby page for patient "P-001"
    Then the page displays patient name "Jane Doe"
    And the page displays surgery status "PreOp"
    And the page displays an ETA of 120 minutes remaining

  Scenario: Patient status updates appear within 2-5 seconds
    Given the family member has the Lobby page open for patient "P-001"
    When the admin publishes a "PatientStatusUpdated" event with:
      | patientId | caseId | status  | etaMinutesRemaining |
      | P-001     | SC-001 | InSurgery | 90                |
    Then within 5 seconds the Lobby page displays status "InSurgery"
    And the ETA updates to 90 minutes remaining

  Scenario: Multiple consecutive status transitions update in sequence
    Given the family member has the Lobby page open for patient "P-001"
    When the following status updates are published in order:
      | status      | etaMinutesRemaining |
      | InSurgery   | 90                  |
      | InRecovery  | 30                  |
      | ReadyForPickup | 0               |
    Then the Lobby page eventually displays status "ReadyForPickup"
    And the ETA displays 0 minutes remaining

  Scenario: PatientStatusUpdated event is emitted on admin update
    When the admin calls "POST /clinic/update" with:
      | patientId | caseId | status    | etaMinutesRemaining |
      | P-001     | SC-001 | InSurgery | 90                  |
    Then a "PatientStatusUpdated" event is emitted on the event backbone
    And the event contains:
      | field               | value     |
      | patientId           | P-001     |
      | caseId              | SC-001    |
      | status              | InSurgery |
      | etaMinutesRemaining | 90        |
    And the event contains a valid "eventId"
    And the event contains a valid "timestampUtc"

  Scenario: API reflects the latest patient status after update
    When the admin publishes a "PatientStatusUpdated" event for patient "P-001" with status "InRecovery" and ETA 25
    And the client calls "GET /patients/P-001/case"
    Then the response contains status "InRecovery"
    And the response contains etaMinutesRemaining 25

  Scenario: Lobby page handles unknown patient gracefully
    When the family member opens the Lobby page for patient "P-UNKNOWN"
    Then the page displays an appropriate "patient not found" message

  @fabric
  Scenario: Patient status events are ingested by Fabric
    When the admin publishes a "PatientStatusUpdated" event for patient "P-001"
    Then the event is forwarded to the Fabric ingestion endpoint
    And the event appears in the Fabric Eventstream for dashboard consumption
