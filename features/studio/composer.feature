@javascript
Feature: Compose a prediction beside the clip
  Background:
    Given I am signed in as "StuntLab"
    When I go to the new market page

  Scenario: Choose a local video and publish it
    When I choose a local composer video
    Then the local composer video should be ready
    When I scrub the composer clip to 1.2 seconds
    And I fill in the market form with:
      | Question  | Will the uploaded clip land? |
      | Outcome 1 | Yes                         |
      | Outcome 2 | No                          |
    And I seal outcome 1 as the answer
    And I press "Publish market"
    Then I should see "Your market is live!"
    And my studio should list "Will the uploaded clip land?" as "Live"

  Scenario: Drop a video onto the preview
    When I drop a local video onto the composer
    Then the local composer video should be ready
    When I scrub the composer clip to 1.2 seconds
    Then the composer should use a paused freeze frame at 1.2 seconds

  Scenario: Add only the outcome fields needed and seal an answer inline
    Then the composer should show 2 outcome fields
    When I fill in the market form with:
      | Outcome 1 | Sticks it |
      | Outcome 2 | Wipes out |
    And I seal outcome 1 as the answer
    Then outcome 1 should be sealed as the answer
    When I add another outcome
    Then the composer should show 3 outcome fields
    When I fill in the market form with:
      | Outcome 3 | Bails before takeoff |
    And I seal outcome 3 as the answer
    Then outcome 3 should be sealed as the answer
    When I fill in the market form with:
      | Outcome 3 | |
    Then no outcome should be sealed as the answer
    When I add another outcome
    Then the composer should show 4 outcome fields
    And the composer should not allow another outcome

  Scenario: Validation keeps an added outcome and the sealed answer
    When I fill in the market form with:
      | Question  | Will she stick the landing? |
      | Clip URL  | not a playable clip        |
      | Outcome 1 | Sticks it                  |
      | Outcome 2 | Wipes out                  |
    And I add another outcome
    And I fill in the market form with:
      | Outcome 3 | Bails before takeoff |
    And I seal outcome 3 as the answer
    And I press "Publish market"
    Then I should see "Clip URL must be an HTTPS link or a root-relative path to a video file"
    And the composer should show 3 outcome fields
    And outcome 3 should still contain "Bails before takeoff"
    And outcome 3 should be sealed as the answer

  Scenario: Scrubbing selects the freeze frame directly
    When I fill in the market form with:
      | Clip URL | /test-clips/clip.mp4 |
    And I scrub the composer clip to 1.2 seconds
    Then the composer should use a paused freeze frame at 1.2 seconds

  Scenario: Fullscreen retains playback controls and the chosen freeze frame
    When I fill in the market form with:
      | Clip URL | /test-clips/clip.mp4 |
    And I enter fullscreen in the composer
    Then the fullscreen composer should keep its player controls available
    When I play and pause the composer clip using the video surface
    And I unmute the composer clip using its overlay
    And I scrub the composer clip to 1.2 seconds
    Then the composer should use a paused freeze frame at 1.2 seconds
    When I exit fullscreen in the composer
    Then the composer should use a paused freeze frame at 1.2 seconds
    And the composer clip should remain unmuted

  Scenario: Testing a paused frame uses the latest playback position
    When I fill in the market form with:
      | Clip URL | /test-clips/clip.mp4 |
    And I scrub the composer clip to 0.5 seconds
    And I play the composer clip past 1.2 seconds
    And I pause the composer clip and remember its frame
    And I test the remembered composer frame
    Then the composer should replay from the beginning before freezing at the remembered frame

  Scenario: Testing during playback captures the frame when clicked
    When I fill in the market form with:
      | Clip URL | /test-clips/clip.mp4 |
    And I scrub the composer clip to 0.5 seconds
    And I play the composer clip past 1.2 seconds
    And I test the currently playing composer frame
    Then the composer should replay from the beginning before freezing at the remembered frame

  Scenario: Repeating a pending freeze test keeps the original frame
    When I fill in the market form with:
      | Clip URL | /test-clips/clip.mp4 |
    And I scrub the composer clip to 0.5 seconds
    And I play the composer clip past 1.2 seconds
    And I test the currently playing composer frame twice before it rewinds
    Then the composer should replay from the beginning before freezing at the remembered frame
