Feature: Handle a message once
  As a service owner
  I want a message delivered more than once to change the data once
  So that a broker that delivers at least once does not repeat the side effects of a handler

  Scenario: The record is stored after the Firestore side effects
    Given a message that a handler has not handled yet
    When the handler stores its side effects in Firestore
    Then the record of the message is stored after them
    And the record is done

  Scenario: A message delivered again is not handled again
    Given a message that a handler has already handled
    When the message is delivered again
    Then the handler does not store its side effects again
    And the result says the message is a duplicate

  Scenario: No record is stored when the Firestore side effects fail
    Given a message that a handler has not handled yet
    When its side effects fail
    Then no record of the message is stored
    And a later delivery handles the message

  Scenario: Two deliveries of the same message at the same time
    Given two deliveries of the same message handled at the same time
    When both run their side effects
    Then only one of them completes
    And the other one fails, so the message is delivered again later

  Scenario: Each handler of a message has its own record
    Given two handlers of the same message
    When both handle it
    Then each handler has its own record of the message

  Scenario: A handling that stops before the record runs again
    Given a handling that stopped after its Firestore side effects and before the record
    When the message is delivered again
    Then the side effects run again and change nothing
    And the record is done
