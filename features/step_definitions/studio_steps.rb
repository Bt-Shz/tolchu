When("I fill in the market form with:") do |table|
  table.rows_hash.each { |field, value| fill_in field, with: value }
end

When("I choose a local composer video") do
  attach_file "market_clip", Rails.root.join("spec/fixtures/files/clip.mp4"), make_visible: true
end

When("I drop a local video onto the composer") do
  data = Base64.strict_encode64(File.binread(Rails.root.join("spec/fixtures/files/clip.mp4")))
  execute_script(<<~JS, data)
    const bytes = Uint8Array.from(atob(arguments[0]), c => c.charCodeAt(0));
    const transfer = new DataTransfer();
    transfer.items.add(new File([bytes], "dropped.mp4", { type: "video/mp4" }));
    document.querySelector(".studio-composer__stage").dispatchEvent(new DragEvent("drop", { bubbles: true, dataTransfer: transfer }));
  JS
end

Then("the local composer video should be ready") do
  expect(page).to have_css(".studio-composer__stage.is-loaded")
  expect(find("video[aria-label='Clip preview']")["src"]).to start_with("blob:")
  expect(page).to have_field("Clip URL", with: "")
  expect(page).to have_css("[data-studio-composer-target='fileName']", text: ".mp4")
end

When("I seal outcome {int} as the answer") do |number|
  choose "sealed_answer_#{number - 1}"
end

Then("the composer should show {int} outcome fields") do |count|
  expect(page).to have_css(".studio-composer__outcome", count:)
end

When("I add another outcome") do
  find("[data-studio-composer-target~='addOutcomeButton']").click
end

Then("the composer should not allow another outcome") do
  expect(page).to have_no_css("[data-studio-composer-target~='addOutcomeButton']:not([disabled])")
end

Then("outcome {int} should be sealed as the answer") do |number|
  expect(page).to have_checked_field("sealed_answer_#{number - 1}")
end

Then("no outcome should be sealed as the answer") do
  expect(page).to have_no_css("input[name='market[sealed_answer]']:checked", visible: :all)
end

Then("outcome {int} should still contain {string}") do |number, label|
  expect(page).to have_field("Outcome #{number}", with: label)
end

When("I scrub the composer clip to {float} seconds") do |seconds|
  expect(page).to have_css(".studio-composer__stage.is-loaded")
  find("input[aria-label='Scrub clip timeline']").execute_script(<<~JS, seconds)
    this.value = arguments[0]
    this.dispatchEvent(new Event('input', { bubbles: true }))
  JS
end

Then("the composer should use a paused freeze frame at {float} seconds") do |seconds|
  expect(find("input[name='market[freeze_at]']", visible: :all).value.to_f).to be_within(0.05).of(seconds)
  video = find("video[aria-label='Clip preview']")
  expect(video.evaluate_script("this.paused")).to be(true)
  expect(video.evaluate_script("this.currentTime")).to be_within(0.15).of(seconds)
  expect(page).to have_no_field("Freeze the clip at (seconds)")
  expect(page).to have_no_button("Use current frame")
end

When("I play the composer clip past {float} seconds") do |seconds|
  find(".studio-stage__video-toggle[aria-label='Play clip']").click
  expect(page).to have_css("video[aria-label='Clip preview']") { |video|
    video.evaluate_script("!this.paused && this.currentTime >= #{seconds}")
  }
end

When("I pause the composer clip and remember its frame") do
  find(".studio-stage__video-toggle[aria-label='Pause clip']").click
  video = find("video[aria-label='Clip preview']")
  expect(video.evaluate_script("this.paused")).to be(true)
  @composer_freeze_frame = video.evaluate_script("this.currentTime")
end

When("I test the remembered composer frame") do
  find("[data-studio-composer-target~='testFreezeButton']").click
end

When("I test the currently playing composer frame") do
  @composer_freeze_frame = evaluate_script(<<~JS)
    (() => {
      const video = document.querySelector('video[aria-label="Clip preview"]')
      const point = video.currentTime
      document.querySelector('[data-studio-composer-target~="testFreezeButton"]').click()
      return point
    })()
  JS
end

When("I test the currently playing composer frame twice before it rewinds") do
  @composer_freeze_frame = evaluate_script(<<~JS)
    (() => {
      const video = document.querySelector('video[aria-label="Clip preview"]')
      const point = video.currentTime
      const button = document.querySelector('[data-studio-composer-target~="testFreezeButton"]')
      button.click()
      button.click()
      return point
    })()
  JS
end

Then("the composer should replay from the beginning before freezing at the remembered frame") do
  expect(page).to have_css("video[aria-label='Clip preview']") { |video|
    video.evaluate_script("!this.paused && this.currentTime > 0 && this.currentTime < 0.7")
  }
  expect(page).to have_css(".studio-composer__stage.is-frozen")
  video = find("video[aria-label='Clip preview']")
  expect(video.evaluate_script("this.paused")).to be(true)
  expect(video.evaluate_script("this.currentTime")).to be_within(0.03).of(@composer_freeze_frame)
  expect(find("input[name='market[freeze_at]']", visible: :all).value.to_f).to be_within(0.03).of(@composer_freeze_frame)
end

When("I enter fullscreen in the composer") do
  expect(page).to have_css(".studio-composer__stage.is-loaded")
  find(".studio-stage__viewport button[aria-label='Enter fullscreen']").click
end

Then("the fullscreen composer should keep its player controls available") do
  expect(page).to have_css(".studio-stage:fullscreen")
  within(".studio-stage:fullscreen") do
    expect(page).to have_css(".studio-stage__viewport button[aria-label='Play clip']")
    expect(page).to have_css(".studio-stage__viewport button[aria-label='Unmute clip']")
    expect(page).to have_css(".studio-stage__viewport button[aria-label='Exit fullscreen']")
    expect(page).to have_css("input[aria-label='Scrub clip timeline']")
    expect(page).to have_button("Test freeze")
  end
end

When("I play and pause the composer clip using the video surface") do
  surface = find(".studio-stage__video-toggle[aria-label='Play clip']")
  expect(surface).to have_no_css("svg")
  surface.click
  expect(page).to have_css(".studio-stage__video-toggle[aria-label='Pause clip']")
  expect(find("video[aria-label='Clip preview']").evaluate_script("this.paused")).to be(false)
  surface.click
  surface.send_keys(:space)
  expect(page).to have_css(".studio-stage__video-toggle[aria-label='Pause clip']")
  surface.send_keys(:enter)
  expect(page).to have_css(".studio-stage__viewport button[aria-label='Play clip']")
  expect(find("video[aria-label='Clip preview']").evaluate_script("this.paused")).to be(true)
end

When("I unmute the composer clip using its overlay") do
  find(".studio-stage__viewport button[aria-label='Unmute clip']").click
  expect(page).to have_css(".studio-stage__viewport button[aria-label='Mute clip'][aria-pressed='true']")
  expect(find("video[aria-label='Clip preview']").evaluate_script("this.muted")).to be(false)
end

When("I exit fullscreen in the composer") do
  find(".studio-stage__viewport button[aria-label='Exit fullscreen']").click
  expect(page).to have_no_css(".studio-stage:fullscreen")
  expect(page).to have_css(".studio-stage__viewport button[aria-label='Enter fullscreen']")
end

Then("the composer clip should remain unmuted") do
  expect(page).to have_css(".studio-stage__viewport button[aria-label='Mute clip'][aria-pressed='true']")
  expect(find("video[aria-label='Clip preview']").evaluate_script("this.muted")).to be(false)
end

Given("another creator already published clip URL {string}") do |url|
  create(:market, creator: find_or_create_user("OriginalClipCreator"), video_url: url)
end

When("I lock betting on {string} from my studio") do |question|
  visit studio_markets_path
  within(studio_card_for(question)) { click_button "Lock betting now" }
end

When("I declare {string} as the result of {string}") do |outcome, question|
  visit studio_markets_path
  within(studio_card_for(question)) do
    select outcome, from: "What happened?"
    click_button "Declare result"
  end
end

When("I cancel {string} from my studio") do |question|
  visit studio_markets_path
  within(studio_card_for(question)) { click_button "Cancel market" }
end

Then("my studio should list {string} as {string}") do |question, badge|
  visit studio_markets_path
  within(studio_card_for(question)) { expect(page).to have_css(".badge", exact_text: badge) }
end

Then("my studio should show a reward of {credits} credits for {string}") do |amount, question|
  visit studio_markets_path
  within(studio_card_for(question)) do
    expect(find(".settlement div", text: "Your reward").find("dd").text(:all)).to eq(helpers.credits(amount))
  end
end

Then("I should be able to declare the result of {string}") do |question|
  within(studio_card_for(question)) { expect(page).to have_button("Declare result") }
end

Then("I should not be able to declare the result of {string}") do |question|
  within(studio_card_for(question)) do
    expect(page).to have_no_button("Declare result")
    expect(page).to have_button("Lock betting now")
  end
end

Then("{string} should no longer accept predictions") do |question|
  sign_in_as(find_or_create_user("latecomer"))
  visit root_path
  within(card_for(question)) do
    expect(page).to have_content("Locked")
    expect(page).to have_no_button("Place bet")
  end
end
