@javascript
Feature: Watch the feed on a computer
  As a fan on a laptop
  I want the clip framed as it is on my phone, with the question, my credits and the menu set around it
  So that the clip stays clean and I can still bet the way I do on my phone

  Background:
    Given a creator "StuntLab" exists
    And "StuntLab" posted a playable clip "Will he land the kickflip?" with outcomes "Lands it" and "Bails" that freezes at 1.0 second

  @desktop
  Scenario: The clip keeps its phone shape, with the bet pad joined to it
    Given I am signed in as "fan"
    When I open the feed and keep it open
    Then the clip for "Will he land the kickflip?" should be as wide as the phone layout and as tall as the window allows
    And the bet pad for "Will he land the kickflip?" should be exactly as wide as its clip and sit directly under it

  @desktop
  Scenario: The question and its creator sit at the bottom left, clear of the clip
    Given I am signed in as "fan"
    When I open the feed and keep it open
    Then the question "Will he land the kickflip?" should sit at the bottom left, clear of its clip
    And the feed should credit "Will he land the kickflip?" to "@StuntLab asks" beside the question

  @desktop
  Scenario: A question at the length limit still fits
    Given "StuntLab" posted a playable clip with a 140-character question
    And I am signed in as "fan"
    When I open the feed and keep it open
    Then the 140-character question should be shown in full, clear of its clip

  @desktop
  Scenario: The dock stays tucked under its bar until I hover it
    Given I am signed in as "fan"
    When I open the feed and keep it open
    Then the pull-up menu tab should be hidden
    And the dock should be tucked away under a bar at the bottom
    When I hover the bar at the bottom
    Then the dock should rise with "Feed", "Wallet", "Post a clip", "Studio" and "Account"
    When I follow "Wallet" in the dock
    Then I should be on my wallet

  @desktop
  Scenario: The dock's account button holds the rest of the menu
    Given I am signed in as "fan"
    When I open the feed and keep it open
    And I hover the bar at the bottom
    And I open the account menu from the dock
    Then the dock menu should offer "How it works" and "Sign out"

  @desktop
  Scenario: Clicking the bar pins the dock open for screens without hover
    Given I am signed in as "fan"
    When I open the feed and keep it open
    And I click the bar at the bottom
    And I move the pointer away from the dock
    Then the dock should rise with "Feed", "Wallet", "Post a clip", "Studio" and "Account"

  @desktop
  Scenario: Stepping to the next clip with the arrow buttons
    Given "StuntLab" posted a playable clip "Does the board flip?" with outcomes "Flips" and "Slides" that freezes at 1.0 second
    When I go to the feed
    And I step to the next clip
    Then the second clip should fill the feed

  @desktop
  Scenario: Hovering a session marker shows which clip it goes back to
    Given I am signed in as "fan"
    When I open the feed and keep it open
    And I flick the bet button toward "Lands it" on "Will he land the kickflip?"
    Then the card for "Will he land the kickflip?" should show my pending bet of 10 credits on "Lands it"
    And the session marker should keep its clip's details out of sight
    When I hover the session marker
    Then a card under the session bar should say "Pending", "Will he land the kickflip?" and "Your pick: Lands it · ◎ 10"

  Scenario: On a phone the feed keeps its pull-up menu and has no dock
    Given I am signed in as "fan"
    When I open the feed and keep it open
    Then the dock should be hidden
    And the menu tab at the bottom should be at least 72 pixels wide and 6 pixels tall
