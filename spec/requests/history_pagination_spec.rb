require "rails_helper"

RSpec.describe "Wallet and Studio history pages" do
  let(:fan) { create(:user) }

  before do
    stub_const("WalletsController::PREDICTIONS_LIMIT", 2)
    stub_const("WalletsController::ACTIVITY_LIMIT", 2)
    stub_const("Studio::MarketsController::PAGE_SIZE", 2)
    sign_in_as fan
  end

  def document
    Nokogiri::HTML5(response.body)
  end

  def loaded_records(class_name)
    count = 0
    listener = ->(*, payload) { count += payload[:record_count] if payload[:class_name] == class_name }
    ActiveSupport::Notifications.subscribed(listener, "instantiation.active_record") { yield }
    count
  end

  it "bounds prediction loading and preserves lifetime statistics on every page" do
    bets = Array.new(4) { place_bet(user: fan, market: create(:market), outcome: "Lands it", stake: 10) }
    winner = bets.first
    market = winner.market
    place_bet(user: create(:user), market:, outcome: "Bails", stake: 10)
    Markets::Lock.call(market:)
    Markets::Resolve.call(market:, winning_outcome_id: winner.outcome_id)
    foreign = place_bet(user: create(:user), market: create(:market), outcome: "Lands it", stake: 10)

    count = loaded_records("Bet") { get wallet_path }

    expect(count).to be <= 3
    expect(document.css(".bet-row").map { |row| row["id"] }).to eq(bets.last(2).reverse.map { |bet| "bet_#{bet.id}" })
    expect(document.at_css("#bet_#{foreign.id}")).to be_nil
    first_stats = document.at_css(".wallet-stats").text
    expect(first_stats).to include("Pending3", "Won1", "Lost0", "Net+9")
    expect(document.at_css('a[href*="bets_page=2"]')).to be_present
    balance = document.at_css("#wallet-balance")["data-wallet-balance-amount-value"].to_i
    expect(document.at_css(".wallet-hero__balance").text.strip).to eq("#{balance.to_fs(:delimited)} credits")

    get wallet_path(bets_page: 2)

    expect(document.css(".bet-row").map { |row| row["id"] }).to eq(bets.first(2).reverse.map { |bet| "bet_#{bet.id}" })
    expect(document.at_css(".wallet-stats").text).to eq(first_stats)
    expect(document.at_css('nav[aria-label="Prediction history pages"]').text).to include("Newer predictions")
    expect(document.at_css('nav[aria-label="Prediction history pages"]').text).not_to include("Older predictions")
  end

  it "paginates activity independently without exposing another user's entries" do
    5.times { fan.wallet.credit!(1, kind: :refund) }
    foreign = create(:user).wallet.credit!(999, kind: :refund)
    entries = fan.ledger_entries.order(created_at: :desc, id: :desc).to_a

    get wallet_path(bets_page: 3, activity_page: 2)

    expect(document.css("tbody tr").map { |row| row["id"] }).to eq(entries[2, 2].map { |entry| "ledger_entry_#{entry.id}" })
    expect(document.at_css("#ledger_entry_#{foreign.id}")).to be_nil
    activity_nav = document.at_css('nav[aria-label="Activity history pages"]')
    expect(activity_nav.css("a").map { |link| link["href"] }).to all(include("bets_page=3"))
    expect(activity_nav.text).to include("Newer activity", "Older activity")

    get wallet_path(activity_page: 3)
    expect(document.css("tbody tr").size).to eq(1)
    expect(document.at_css('nav[aria-label="Activity history pages"]').text).not_to include("Older activity")
  end

  it "handles invalid wallet page parameters and empty later pages safely" do
    place_bet(user: fan, market: create(:market), outcome: "Lands it", stake: 10)
    [ "-1", "0", "1.5", "oops", "9" * 100, [ "2" ] ].each do |invalid|
      get wallet_path, params: { bets_page: invalid, activity_page: invalid }

      expect(response).to have_http_status(:ok)
      expect(document.css(".bet-row").size).to eq(1)
    end

    get wallet_path(bets_page: 99, activity_page: 99)
    expect(response).to have_http_status(:ok)
    expect(response.body).to include("No predictions on this page.", "Newer predictions", "Newer activity")
  end

  it "orders Studio phases before limiting and keeps earnings across all pages" do
    locked = create(:market, :locked, creator: fan)
    expired = create(:market, :expired, creator: fan)
    open_market = create(:market, creator: fan)
    resolved = create(:market, :locked, creator: fan)
    Markets::Resolve.call(market: resolved, winning_outcome_id: resolved.outcomes.first.id)
    fan.wallet.credit!(7, kind: :creator_reward, market: resolved)
    foreign = create(:market, :locked)
    create(:user).wallet.credit!(900, kind: :creator_reward, market: foreign)

    count = loaded_records("Market") { get studio_markets_path }

    expect(count).to be <= 3
    expect(document.css("article.studio-card").map { |card| card["id"] }).to eq([ expired, locked ].map { |market| "studio_market_#{market.id}" })
    expect(document.at_css("#creator-earnings-total").text).to eq("7 credits")
    expect(document.at_css("#studio_market_#{foreign.id}")).to be_nil

    get studio_markets_path(page: 2)

    expect(document.css("article.studio-card").map { |card| card["id"] }).to eq([ open_market, resolved ].map { |market| "studio_market_#{market.id}" })
    expect(document.at_css("#creator-earnings-total").text).to eq("7 credits")
    expect(document.at_css("#studio_market_#{resolved.id}").text).to include("Your reward7 credits")
    expect(document.at_css('nav[aria-label="Studio market pages"]').text).to include("Previous markets")
    expect(document.at_css('nav[aria-label="Studio market pages"]').text).not_to include("More markets")
  end

  it "handles invalid Studio pages and keeps later empty pages navigable" do
    market = create(:market, creator: fan)
    [ "-1", "0", "1.5", "oops", "9" * 100, [ "2" ] ].each do |invalid|
      get studio_markets_path, params: { page: invalid }

      expect(response).to have_http_status(:ok)
      expect(document.at_css("#studio_market_#{market.id}")).to be_present
    end

    get studio_markets_path(page: 99)
    expect(response).to have_http_status(:ok)
    expect(response.body).to include("No markets on this page", "Previous markets")
  end
end
