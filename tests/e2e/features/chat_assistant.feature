@chat @ai
Feature: Visitor Chat Assistant
  As a hospital visitor
  I want to chat with an AI assistant embedded in the app
  So that I can get directions, understand medical terms, and find information quickly

  Background:
    Given the system is running in "local" mode
    And the knowledge base is loaded with:
      | document                    |
      | hospital_navigation.md      |
      | visitor_faq.md              |
      | cafe_help.md                |
      | medical_terms_glossary.md   |

  # --- Basic Chat Interaction ---

  @smoke
  Scenario: Visitor opens the chat widget and sends a message
    When the visitor opens the Chat page
    And the visitor sends the message "How do I get to the café?"
    Then the assistant responds with directions to the café
    And a chat session is created with a valid "sessionId"

  Scenario: Chat API accepts a new message and returns a response
    When the client calls "POST /chat" with:
      | message                       |
      | How do I get to the café?     |
    Then the response contains:
      | field     | present |
      | sessionId | yes     |
      | message   | yes     |
      | metadata  | yes     |
    And the response message includes relevant navigation information

  Scenario: Chat maintains session context across multiple messages
    Given the visitor has an active chat session "SESS-001"
    When the visitor sends "Where is the pharmacy?" in session "SESS-001"
    And then sends "How about the gift shop?" in session "SESS-001"
    Then both responses are associated with session "SESS-001"
    And the assistant can reference prior context if relevant

  # --- Navigation Questions ---

  Scenario: Visitor asks for directions to various hospital locations
    When the visitor asks "How do I get to the cafeteria?"
    Then the assistant provides navigation instructions
    And the response is sourced from the knowledge base

  Scenario: Visitor asks about nearby café options
    When the visitor asks "What food options are available nearby?"
    Then the assistant describes café offerings
    And the response references the café help knowledge base

  # --- Medical Term Explanations ---

  @smoke
  Scenario: Visitor asks about a medical term and receives explanation with disclaimer
    When the visitor asks "What does 'tachycardia' mean?"
    Then the assistant provides a high-level explanation of tachycardia
    And the response includes a disclaimer containing "not a medical professional"
    And the response includes guidance to "confirm with your care team"

  Scenario: Medical term disclaimer is always present for health-related questions
    When the visitor asks "What is an MRI?"
    Then the response includes a medical disclaimer
    When the visitor asks "What does CBC stand for in blood tests?"
    Then the response includes a medical disclaimer

  Scenario: Non-medical questions do not include medical disclaimer
    When the visitor asks "Where is the parking garage?"
    Then the response does not include a medical disclaimer

  # --- KB-First Answering Strategy (Section 7.4) ---

  @smoke
  Scenario: Known question is answered from knowledge base without calling LLM
    Given the knowledge base contains an entry for "café directions"
    When the visitor asks "How do I get to the café?"
    Then the response is served from the knowledge base
    And the response metadata indicates "kbHit" is true
    And no LLM call is made

  Scenario: Answering strategy follows KB → exact cache → semantic cache → LLM
    Given the knowledge base does not contain an answer for "What is the Wi-Fi password?"
    And the exact cache does not contain a match
    And the semantic cache does not contain a match
    When the visitor asks "What is the Wi-Fi password?"
    Then the LLM is called to generate a response
    And the response metadata indicates "kbHit" is false

  Scenario: Exact cache hit avoids LLM call
    Given the visitor previously asked "Where is the elevator?"
    And the response was cached
    When the visitor asks "Where is the elevator?" again
    Then the response is served from the exact cache
    And the response metadata indicates "cacheHitType" is "exact"
    And no LLM call is made

  # --- Response Metadata ---

  Scenario: Chat response includes performance and source metadata
    When the visitor sends a chat message
    Then the response metadata includes:
      | field        | present |
      | model        | yes     |
      | latencyMs    | yes     |
      | kbHit        | yes     |
      | cacheHitType | yes     |
      | cachedTokens | yes     |

  # --- Edge Cases ---

  Scenario: Empty message is rejected
    When the client calls "POST /chat" with an empty message
    Then the API returns a 400 error with an appropriate message

  Scenario: Very long message is handled gracefully
    When the visitor sends a message exceeding 5000 characters
    Then the assistant responds without error
    Or the API returns a 413 error with a message length limit notice
