@flow-c @notifications @email
Feature: Low-Stock Email Notifications
  As a hospital operations manager
  I want to receive email alerts when café items are running low
  So that I can coordinate restocking even when I'm not watching the kitchen dashboard

  Background:
    Given the system is running in "local" mode
    And the email mode is set to "local"
    And the following notification subscriptions exist:
      | subscriptionId | itemId | emailTo              | enabled |
      | SUB-001        | M-001  | ops@hospital.demo    | true    |
      | SUB-002        | M-002  | ops@hospital.demo    | true    |
      | SUB-003        | M-001  | chef@hospital.demo   | false   |

  # --- Flow C: Low stock → email notification ---

  @smoke
  Scenario: Low-stock detection triggers email notification to subscribed recipients
    When a "LowStockDetected" event is emitted for item "M-001" with onHandQty 2 and threshold 3
    Then the notification handler looks up subscriptions for item "M-001"
    And an email notification record is created with status "Queued" for "ops@hospital.demo"
    And a "LowStockEmailNotificationQueued" event is emitted
    And the email sender sends the notification
    And the notification status updates to "Sent"
    And an "EmailSent" event is emitted

  Scenario: Email notification is not sent to disabled subscriptions
    When a "LowStockDetected" event is emitted for item "M-001"
    Then no email is sent to "chef@hospital.demo"
    And only enabled subscriptions receive notifications

  Scenario: Email content includes required low-stock details
    When a low-stock email is generated for item "M-001" with onHandQty 2 and threshold 3
    Then the email body includes:
      | content                        |
      | item name "Turkey Sandwich"    |
      | current on-hand quantity of 2  |
      | reorder threshold of 3         |
      | suggested replenishment quantity |
      | link to kitchen ops page       |

  Scenario: LowStockEmailNotificationQueued event has correct schema
    When a "LowStockEmailNotificationQueued" event is emitted
    Then the event contains:
      | field        | present |
      | eventId      | yes     |
      | timestampUtc | yes     |
      | itemId       | yes     |
      | to           | yes     |
      | subject      | yes     |

  Scenario: EmailSent event is emitted after successful send
    Given a queued email notification "NOTIF-001" exists
    When the email sender processes notification "NOTIF-001"
    Then an "EmailSent" event is emitted with:
      | field             | present |
      | eventId           | yes     |
      | timestampUtc      | yes     |
      | notificationId    | yes     |
      | to                | yes     |
      | providerMessageId | yes     |

  Scenario: Failed email send updates status to Failed
    Given the email sender is configured to simulate failure
    When the email sender processes a queued notification
    Then the notification status updates to "Failed"
    And an error is logged with the failure reason

  # --- Local mode stub ---

  Scenario: Local mode logs emails to console instead of sending
    Given the email mode is set to "local"
    When a low-stock email notification is triggered
    Then the email content is logged to the console
    And no external email service is called

  # --- Subscription Management ---

  Scenario: Operations manager views notification subscriptions
    When the client calls "GET /notifications/subscriptions"
    Then the response contains all subscription entries
    And each entry includes "subscriptionId", "itemId", "emailTo", "enabled", and "createdUtc"

  Scenario: Operations manager creates a new notification subscription
    When the client calls "POST /notifications/subscriptions" with:
      | itemId | emailTo                | enabled |
      | M-004  | manager@hospital.demo  | true    |
    Then a new subscription is created
    And the response contains a valid "subscriptionId"

  Scenario: Operations manager sends a test email
    When the client calls "POST /notifications/test" with:
      | to                  |
      | ops@hospital.demo   |
    Then a test email is sent (or logged in local mode)
    And the response confirms the test was processed

  # --- No duplicate notifications ---

  Scenario: Duplicate low-stock events within a short window do not send duplicate emails
    When a "LowStockDetected" event is emitted for item "M-001"
    And another "LowStockDetected" event for "M-001" follows within 60 seconds
    Then only one email notification is sent for item "M-001"

  @fabric
  Scenario: Email notification events are ingested by Fabric
    When an "EmailSent" event is emitted
    Then the event is forwarded to the Fabric ingestion endpoint
    And the emails-sent metric updates in the Fabric dashboard
