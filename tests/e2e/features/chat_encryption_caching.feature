@chat @encryption @caching
Feature: Chat Encryption and Caching
  As a system operator
  I want chat sessions to be stored with encryption and optimized with caching
  So that patient privacy is protected and costs are minimized

  Background:
    Given the system is running in "local" mode

  # --- 7.1 Encrypted Chat Session Storage ---

  @smoke @security
  Scenario: Chat sessions are stored with encryption enabled
    Given ENCRYPTION_MODE is set to "client_side"
    When the visitor sends a message in a new chat session
    Then the chat session is persisted to the chat store
    And the session content is encrypted before storage
    And the stored record is not readable as plain text

  Scenario: Chat messages are associated with their session
    Given a chat session "SESS-001" exists
    When the visitor sends 3 messages in session "SESS-001"
    Then 3 ChatMessage records are stored for session "SESS-001"
    And each record includes "messageId", "role", "content", and "timestampUtc"

  Scenario: Encrypted sessions can be decrypted for authorized access
    Given ENCRYPTION_MODE is set to "client_side"
    And a chat session "SESS-002" exists with encrypted messages
    When an authorized service retrieves session "SESS-002"
    Then the messages are decrypted and returned as plain text

  Scenario: Chat storage works in local mode without encryption
    Given ENCRYPTION_MODE is set to "none"
    When the visitor sends a message in a new chat session
    Then the chat session is persisted to local storage
    And the session content is stored as plain text

  @security
  Scenario: Raw chat transcripts are not exposed in dashboards
    Given a chat session with sensitive visitor questions exists
    When chat data is sent to Fabric for analytics
    Then only aggregate metrics are included (not raw transcripts)
    And no plain-text message content appears in the analytics pipeline

  # --- 7.2 Prompt Caching (Required Cost Optimization) ---

  @smoke
  Scenario: System prompt prefix is structured for prompt caching
    When the visitor sends a chat message
    Then the prompt sent to the AI model has a stable prefix containing:
      | prefix_component     |
      | system instructions  |
      | tool definitions     |
      | format examples      |
    And the user question is appended at the end of the prompt

  Scenario: Prompt caching reduces token cost on subsequent calls
    When the visitor sends a first message in a session
    And then sends a second message in the same session
    Then the response metadata for the second message shows "cachedTokens" greater than 0

  Scenario: Cached tokens count is captured in telemetry
    When the visitor sends multiple messages in a session
    Then the ChatResponseMetadata records include "cachedTokens" values
    And the admin telemetry endpoint aggregates total cached tokens

  # --- 7.3 Semantic Caching (Optional) ---

  Scenario: Semantically similar questions return cached response when enabled
    Given ENABLE_SEMANTIC_CACHE is set to "true"
    And the visitor previously asked "Where can I find the café?"
    When the visitor asks "How do I get to the cafeteria?"
    Then the response is served from the semantic cache
    And the response metadata indicates "cacheHitType" is "semantic"
    And no LLM call is made

  Scenario: Semantic cache respects similarity threshold
    Given ENABLE_SEMANTIC_CACHE is set to "true"
    And SEMANTIC_CACHE_THRESHOLD is set to 0.85
    And the visitor previously asked "Where is the café?"
    When the visitor asks "What kind of food do you serve?"
    Then the semantic similarity is below 0.85
    And the response is not served from cache
    And the LLM is called

  Scenario: Semantic cache is bypassed when disabled
    Given ENABLE_SEMANTIC_CACHE is set to "false"
    When two semantically similar questions are asked
    Then both questions result in LLM calls
    And no semantic cache lookup occurs

  # --- ChatResponseMetadata ---

  Scenario: Every chat response generates a metadata record
    When the visitor sends a chat message
    Then a ChatResponseMetadata record is created with:
      | field        | present |
      | sessionId    | yes     |
      | messageId    | yes     |
      | model        | yes     |
      | latencyMs    | yes     |
      | kbHit        | yes     |
      | cacheHitType | yes     |
      | cachedTokens | yes     |
