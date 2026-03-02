@flow-b @inventory
Feature: Inventory Management and Low-Stock Detection
  As the hospital operations system
  I want inventory to auto-update when orders are placed and detect low-stock conditions
  So that the café never runs out of premade items unexpectedly

  Background:
    Given the system is running in "local" mode
    And inventory is initialized as:
      | itemId | name            | onHandQty | reorderThreshold |
      | M-001  | Turkey Sandwich | 10        | 3                |
      | M-002  | Caesar Salad    | 5         | 2                |
      | M-004  | Coffee          | 20        | 5                |

  # --- Inventory Decrement on Order ---

  @smoke
  Scenario: Placing an order decrements inventory for premade items
    When an order is placed for 2x item "M-001"
    Then the inventory for "M-001" decreases from 10 to 8
    And an "InventoryAdjusted" event is emitted with:
      | field              | value |
      | itemId             | M-001 |
      | deltaQty           | -2    |
      | resultingOnHandQty | 8     |

  Scenario: Ordering multiple premade items decrements each independently
    When an order is placed for 1x item "M-001" and 3x item "M-004"
    Then the inventory for "M-001" decreases to 9
    And the inventory for "M-004" decreases to 17
    And two "InventoryAdjusted" events are emitted

  Scenario: Made-to-order items do not affect inventory
    Given a menu item "M-003" with type "MadeToOrder"
    When an order is placed for 1x item "M-003"
    Then no "InventoryAdjusted" event is emitted for item "M-003"

  # --- Low-Stock Detection ---

  @smoke
  Scenario: Low-stock is detected when inventory falls below threshold
    Given inventory for "M-002" is at 3 units with reorder threshold 2
    When an order is placed for 2x item "M-002"
    Then inventory for "M-002" decreases to 1
    And a "LowStockDetected" event is emitted with:
      | field      | value |
      | itemId     | M-002 |
      | onHandQty  | 1     |
      | threshold  | 2     |

  Scenario: No low-stock event when inventory remains above threshold
    Given inventory for "M-001" is at 10 units with reorder threshold 3
    When an order is placed for 1x item "M-001"
    Then inventory for "M-001" decreases to 9
    And no "LowStockDetected" event is emitted

  Scenario: Low-stock detected at exactly threshold level
    Given inventory for "M-004" is at 6 units with reorder threshold 5
    When an order is placed for 1x item "M-004"
    Then inventory for "M-004" decreases to 5
    And no "LowStockDetected" event is emitted

  Scenario: Low-stock detected when crossing below threshold
    Given inventory for "M-004" is at 6 units with reorder threshold 5
    When an order is placed for 2x item "M-004"
    Then inventory for "M-004" decreases to 4
    And a "LowStockDetected" event is emitted for item "M-004"

  Scenario: Multiple consecutive orders eventually trigger low-stock
    Given inventory for "M-001" is at 5 units with reorder threshold 3
    When an order is placed for 1x item "M-001"
    Then no "LowStockDetected" event is emitted
    When another order is placed for 2x item "M-001"
    Then a "LowStockDetected" event is emitted for item "M-001" with onHandQty 2

  @fabric
  Scenario: Inventory events are ingested by Fabric
    When an "InventoryAdjusted" event is emitted
    Then the event is forwarded to the Fabric ingestion endpoint
    And inventory health metrics update in the Fabric dashboard
