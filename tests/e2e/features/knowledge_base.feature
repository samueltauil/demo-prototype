@chat @knowledge-base
Feature: Self-Updating Knowledge Base
  As a system operator
  I want the knowledge base to grow and improve based on visitor interactions
  So that common questions are answered consistently and without unnecessary LLM calls

  Background:
    Given the system is running in "local" mode
    And KB_MODE is set to "learning"
    And the knowledge base is bootstrapped with:
      | document                   | content_type |
      | hospital_navigation.md     | directions   |
      | visitor_faq.md             | faq          |
      | cafe_help.md               | cafe         |
      | medical_terms_glossary.md  | medical      |

  # --- 7.5 Bootstrap KB ---

  @smoke
  Scenario: Knowledge base is initialized with bootstrap documents
    When the system starts
    Then the knowledge base contains documents for:
      | title                      |
      | hospital_navigation        |
      | visitor_faq                |
      | cafe_help                  |
      | medical_terms_glossary     |
    And each document is indexed for retrieval (vector search or tagged lookup)

  Scenario: KB documents include version and approval status
    When the client queries the knowledge base
    Then each KnowledgeBaseDoc record includes:
      | field     | present |
      | docId     | yes     |
      | title     | yes     |
      | content   | yes     |
      | tags      | yes     |
      | version   | yes     |
      | approved  | yes     |
      | updatedUtc | yes    |

  # --- Question Clustering and Candidate Creation ---

  @smoke
  Scenario: Repeated similar questions create a KB candidate
    Given KB_PROMOTE_MIN_FREQUENCY is set to 5
    And KB_PROMOTE_MIN_CONFIDENCE is set to 0.8
    When 5 visitors ask semantically similar questions about "parking availability"
    Then a KnowledgeBaseCandidate is created with:
      | field           | present |
      | candidateId     | yes     |
      | clusterId       | yes     |
      | sampleQuestions | yes     |
      | proposedAnswer  | yes     |
      | frequency       | 5       |
      | status          | pending |

  Scenario: Questions below frequency threshold do not create candidates
    Given KB_PROMOTE_MIN_FREQUENCY is set to 5
    When only 3 visitors ask about "visiting hours"
    Then no KnowledgeBaseCandidate is created for this topic

  Scenario: Low-confidence clusters do not create candidates
    Given KB_PROMOTE_MIN_CONFIDENCE is set to 0.8
    When 10 visitors ask loosely related questions with cluster confidence 0.6
    Then no KnowledgeBaseCandidate is created

  # --- Candidate Promotion ---

  Scenario: Auto-promote candidate in demo mode
    Given KB_AUTO_PROMOTE is set to "true"
    And a KnowledgeBaseCandidate exists with frequency 5 and confidence 0.85
    When the promotion pipeline runs
    Then the candidate status changes to "approved"
    And a new KnowledgeBaseDoc is created from the candidate
    And the KB index is refreshed

  Scenario: Candidate requires admin approval in realistic mode
    Given KB_AUTO_PROMOTE is set to "false"
    And a KnowledgeBaseCandidate exists with frequency 5 and confidence 0.85
    When the promotion pipeline runs
    Then the candidate status remains "pending"
    And the candidate is visible in the admin panel for review

  Scenario: Admin approves a KB candidate manually
    Given KB_AUTO_PROMOTE is set to "false"
    And a KnowledgeBaseCandidate "CAND-001" exists with status "pending"
    When the admin approves candidate "CAND-001"
    Then the candidate status changes to "approved"
    And a new KnowledgeBaseDoc is created from the candidate
    And the KB index is refreshed

  Scenario: Admin rejects a KB candidate
    Given a KnowledgeBaseCandidate "CAND-002" exists with status "pending"
    When the admin rejects candidate "CAND-002"
    Then the candidate status changes to "rejected"
    And no new KnowledgeBaseDoc is created

  # --- KB Effectiveness ---

  Scenario: Promoted KB entries reduce LLM calls for that topic
    Given a KnowledgeBaseDoc exists for "parking availability"
    When a visitor asks "Where can I park?"
    Then the response is served from the knowledge base
    And no LLM call is made
    And the response metadata shows "kbHit" is true

  Scenario: KB index refresh makes new entries immediately available
    Given a new KnowledgeBaseDoc is promoted
    When the KB index is refreshed
    And a visitor asks a question matching the new doc
    Then the response is served from the refreshed knowledge base

  # --- Static KB Mode ---

  Scenario: Static KB mode does not create candidates
    Given KB_MODE is set to "static"
    When 10 visitors ask the same question
    Then no KnowledgeBaseCandidate records are created
    And all responses follow the standard KB → cache → LLM pipeline
