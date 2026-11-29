# Steps for the desktop feed. Scenarios tagged @desktop run in a laptop-sized window; the rest keep the phone size.

PHONE_WINDOW = [ 430, 932 ].freeze
DESKTOP_WINDOW = [ 1280, 800 ].freeze
LONG_QUESTION = ("Does the kid on the scooter clear all nine stairs, clip the last-second rail, bail halfway " \
                 "down, or pull off something nobody has ever seen?").freeze

Before("@desktop") { page.current_window.resize_to(*DESKTOP_WINDOW) }
After("@desktop") { page.current_window.resize_to(*PHONE_WINDOW) }

module DesktopFeed
  def box(element)
    element.evaluate_script("this.getBoundingClientRect().toJSON()")
  end

  def framed_card(question)
    card_for(question)
  end

  # Polls until the block holds, for movement that Capybara's own matchers cannot wait on (a smooth scroll).
  def settled
    deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + Capybara.default_max_wait_time
    until (held = yield) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
      sleep 0.05
    end
    held
  end
end
World(DesktopFeed)

Given("{string} posted a playable clip with a 140-character question") do |creator|
  expect(LONG_QUESTION.length).to eq(140)
  post_market(creator: find_or_create_user(creator), question: LONG_QUESTION, outcomes: [ "Clears", "Bails" ])
    .update_columns(video_url: TEST_CLIP, freeze_at: 1.0)
end

Then("the clip for {string} should be as wide as the phone layout and as tall as the window allows") do |question|
  frame = box(framed_card(question).find("video"))
  # 24px above, the bet pad (166px) and the dock's bar (40px) below.
  room = evaluate_script("window.innerHeight") - 24 - 166 - 40
  expect(frame["height"]).to be_within(1).of([ room, 480 * 16 / 9.0 ].min)
  expect(frame["width"]).to be_within(1).of([ 480, room * 4 / 5.0 ].min)
  expect(frame["width"] / frame["height"]).to be_between(9 / 16.0 - 0.005, 4 / 5.0 + 0.005)
end

Then("the bet pad for {string} should be exactly as wide as its clip and sit directly under it") do |question|
  card = framed_card(question)
  clip = box(card.find("video"))
  pad = box(card.find(".bet-pad", match: :first))
  expect(pad["left"]).to be_within(0.5).of(clip["left"])
  expect(pad["right"]).to be_within(0.5).of(clip["right"])
  expect(pad["top"]).to be_within(0.5).of(clip["bottom"])
end

Then("the question {string} should sit at the bottom left, clear of its clip") do |question|
  card = framed_card(question)
  clip = box(card.find("video"))
  title = box(card.find(".clip-card__question"))
  pool = box(card.find(".clip-card__pool"))
  expect(title["right"]).to be < clip["left"]
  expect(title["left"]).to be < 60
  expect(evaluate_script("window.innerHeight") - pool["bottom"]).to be_within(1).of(24)
end

Then("the feed should credit {string} to {string} beside the question") do |question, byline|
  card = framed_card(question)
  credit = card.find(".clip-card__byline", text: byline)
  expect(box(credit)["left"]).to be_within(0.5).of(box(card.find(".clip-card__question"))["left"])
end

Then("the 140-character question should be shown in full, clear of its clip") do
  card = framed_card(LONG_QUESTION)
  title = card.find(".clip-card__question")
  expect(title[:class]).to include("clip-card__question--long")
  expect(title.evaluate_script("this.scrollHeight <= this.clientHeight + 1")).to be(true)
  expect(box(title)["right"]).to be < box(card.find("video"))["left"]
  expect(box(title)["top"]).to be > 150
end

Then("the pull-up menu tab should be hidden") do
  expect(page).to have_no_css('button[aria-label="Open menu"]', visible: :visible)
end

When("I open the account menu from the dock") do
  find('.desk-dock button[aria-label="Account"]').click
end

Then("the dock menu should offer {string} and {string}") do |link, button|
  expect(page).to have_css('.desk-dock button[aria-expanded="true"]')
  within(".account-sheet__links") do
    expect(page).to have_link(link, visible: :visible)
    expect(page).to have_button(button, visible: :visible)
    expect(page).to have_no_link("Wallet", visible: :visible)
  end
end

When("I follow {string} in the dock") do |label|
  find(".desk-dock a[aria-label='#{label}']").click
end

When("I step to the next clip") do
  expect(page).to have_css("article.clip-card", count: 2)
  find('button[aria-label="Next clip"]').click
end

Then("the second clip should fill the feed") do
  expect(page).to have_css("article.clip-card", count: 2)
  second = all("article.clip-card")[1]
  expect(settled { box(second)["top"].abs <= 1 }).to be(true)
end

Then("the dock should be hidden") do
  expect(page).to have_no_css(".desk-dock", visible: :visible)
  expect(page).to have_no_css(".desk-mark", visible: :visible)
  expect(page).to have_css('button[aria-label="Open menu"]', visible: :visible)
end

Then("the session marker should keep its clip's details out of sight") do
  expect(page).to have_css("#session-strip a.session-tile--pending")
  expect(page).to have_no_css("#session-strip .session-card", visible: :visible)
end

When("I hover the session marker") do
  find("#session-strip a.session-tile").hover
end

Then("a card under the session bar should say {string}, {string} and {string}") do |status, question, pick|
  card = find("#session-strip .session-card", visible: :visible)
  expect(card.find(".session-card__status").text).to eq(status)
  expect(card.find(".session-card__question").text).to eq(question)
  expect(card.find(".session-card__pick").text).to eq(pick)
  expect(box(card)["top"]).to be > box(find("#session-strip a.session-tile"))["bottom"]
  expect(box(card)["right"]).to be <= evaluate_script("window.innerWidth")
end

DOCK_BAR = '.desk-dock-zone button[aria-label="Show menu"]'.freeze

Then("the dock should be tucked away under a bar at the bottom") do
  expect(page).to have_css(DOCK_BAR, visible: :visible)
  expect(page).to have_no_css("nav.desk-dock", visible: :visible)
  bar = find(DOCK_BAR).evaluate_script('(() => { const pill = getComputedStyle(this, "::before"); return [ parseFloat(pill.width), parseFloat(pill.height) ] })()')
  expect(bar[0]).to be >= 140
  expect(bar[1]).to be >= 6
end

When("I hover the bar at the bottom") do
  find(DOCK_BAR).hover
end

When("I click the bar at the bottom") do
  find(DOCK_BAR).click
end

When("I move the pointer away from the dock") do
  find("a.desk-mark").hover
end

Then("the dock should rise with {string}, {string}, {string}, {string} and {string}") do |*labels|
  dock = find("nav.desk-dock", visible: :visible)
  expect(dock.all(".desk-dock__item").map { |item| item["aria-label"] }).to eq(labels)
  expect(settled { dock.evaluate_script("getComputedStyle(this).opacity") == "1" }).to be(true)
end
