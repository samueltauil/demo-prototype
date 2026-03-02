@flow-b @cafe @ordering
Feature: Café Ordering
  As a hospital visitor
  I want to browse the café menu and place orders from the app
  So that I can get food and drinks without leaving the waiting area

  Background:
    Given the system is running in "local" mode
    And the café menu contains the following items:
      | itemId | name            | type        | price |
      | M-001  | Turkey Sandwich | Premade     | 8.99  |
      | M-002  | Caesar Salad    | Premade     | 7.49  |
      | M-003  | Grilled Panini  | MadeToOrder | 9.99  |
      | M-004  | Coffee          | Premade     | 3.49  |
    And inventory for premade items is:
      | itemId | onHandQty | reorderThreshold |
      | M-001  | 10        | 3                |
      | M-002  | 5         | 2                |
      | M-004  | 20        | 5                |

  # --- Menu Browsing ---

  @smoke
  Scenario: Visitor views the café menu
    When the visitor opens the Café page
    Then the page displays all menu items with name, type, and price
    And items are organized by type

  Scenario: API returns the full café menu
    When the client calls "GET /cafe/menu"
    Then the response contains 4 menu items
    And each item includes "itemId", "name", "type", and "price"

  Scenario: API returns current inventory levels
    When the client calls "GET /cafe/inventory"
    Then the response includes inventory for all premade items
    And each entry includes "itemId", "onHandQty", "reorderThreshold", and "lastUpdatedUtc"

  # --- Ordering ---

  @smoke
  Scenario: Visitor places a simple order
    When the visitor adds 1x "Turkey Sandwich" to the cart
    And the visitor submits the order
    Then the order is created with status "Placed"
    And the visitor sees an order confirmation with the orderId

  Scenario: OrderPlaced event is emitted when an order is submitted
    When the client calls "POST /cafe/order" with:
      | items                        |
      | [{"itemId":"M-001","qty":2}] |
    Then the response contains a valid "orderId" and status "Placed"
    And an "OrderPlaced" event is emitted with:
      | field | value |
      | items | [{"itemId":"M-001","qty":2}] |
    And the event contains a valid "eventId" and "timestampUtc"

  Scenario: Visitor places an order with multiple items
    When the visitor adds 2x "Turkey Sandwich" and 1x "Coffee" to the cart
    And the visitor submits the order
    Then the order is created with status "Placed"
    And the order total reflects the sum of all items

  Scenario: Visitor checks order status after placing
    Given the visitor has placed an order with orderId "ORD-100"
    When the client calls "GET /cafe/orders/ORD-100"
    Then the response contains:
      | field   | value  |
      | orderId | ORD-100 |
      | status  | Placed  |

  # --- Order Status Tracking ---

  Scenario: Order status transitions from Placed to Ready
    Given the visitor has placed an order with orderId "ORD-101"
    When the order "ORD-101" is marked as "Ready"
    Then the Café page shows order "ORD-101" with status "Ready"

  Scenario: Visitor sees live order status updates
    Given the visitor has placed an order
    And the visitor is viewing the order status on the Café page
    When the order status changes to "Preparing"
    Then within 5 seconds the page reflects status "Preparing"
