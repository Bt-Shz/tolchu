require "rails_helper"

RSpec.describe "Wallet" do
  it "requires a signed-in user" do
    get wallet_path
    expect(response).to redirect_to(new_session_path)
  end

  context "when signed in" do
    let(:fan) { User.register(username: "fan", email_address: "fan@example.com", password: "password123") }
    let(:market) { create(:market, question: "Will the free throw go in?", outcome_labels: %w[Swish Brick]) }
    let(:other_market) { create(:market, question: "Will he land the kickflip?") }

    before { sign_in_as fan }

    it "uses the pull-up menu instead of a nav bar, and offers a top-up pill" do
      get wallet_path

      expect(response.body).not_to include(%(class="topbar"))
      expect(response.body).to include("account-sheet__handle", %(href="/">Feed</a>), %(aria-label="Add Tolchu Points"))
    end

    it "shows the balance, predictions, results, and every credit movement" do
      place_bet(user: fan, market:, outcome: "Swish", stake: 100)
      place_bet(user: create(:user), market:, outcome: "Brick", stake: 100)
      place_bet(user: fan, market: other_market, outcome: "Bails", stake: 40)
      Markets::Lock.call(market:)
      Markets::Resolve.call(market:, winning_outcome_id: outcome(market, "Swish").id)

      get wallet_path

      expect(Nokogiri::HTML5(response.body).at_css(".wallet-hero__balance").text).to eq("1,050 credits")
      document = Nokogiri::HTML5(response.body)
      expect(document.css(".ledger__status").map(&:text)).to include("Won", "Pending")
      expect(document.css(".ledger__net").text).to include("+90")
      expect(response.body).to include("Welcome bonus", "Prediction on “Will the free throw go in?”", "Won “Will the free throw go in?”")
      expect(response.body).to include("−100", "+190", "+1,000")
    end

    it "shows lost and refunded predictions" do
      place_bet(user: fan, market:, outcome: "Swish", stake: 30)
      place_bet(user: create(:user), market:, outcome: "Brick", stake: 30)
      place_bet(user: fan, market: other_market, outcome: "Bails", stake: 20)
      Markets::Lock.call(market:)
      Markets::Resolve.call(market:, winning_outcome_id: outcome(market, "Brick").id)
      Markets::Cancel.call(market: other_market)

      get wallet_path

      document = Nokogiri::HTML5(response.body)
      expect(document.css(".ledger__status").map(&:text)).to include("Lost", "Refunded")
      expect(document.css(".ledger__net").text).to include("−30")
      expect(response.body).to include("Refund for “Will he land the kickflip?”")
    end

    it "nudges new users toward the feed" do
      get wallet_path
      expect(response.body).to include("No predictions yet.")
    end
  end
end
