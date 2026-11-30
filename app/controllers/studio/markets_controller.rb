module Studio
  class MarketsController < ApplicationController
    PAGE_SIZE = 25

    before_action :set_market, only: %i[ lock resolve cancel ]

    def index
      Markets::SettleSealed.call(scope: Current.user.created_markets)
      @page = Integer(params[:page].to_s, exception: false)
      @page = 1 unless @page&.between?(1, 100_000)
      phase_order = Market.sanitize_sql_array([
        "CASE WHEN status = 'locked' OR (status = 'open' AND locks_at <= ?) THEN 0 WHEN status = 'open' THEN 1 WHEN status = 'resolved' THEN 2 ELSE 3 END", Time.current
      ])
      @markets = Current.user.created_markets.includes(:outcomes, :winning_outcome)
                        .order(Arel.sql(phase_order), created_at: :desc, id: :desc)
                        .limit(PAGE_SIZE + 1).offset((@page - 1) * PAGE_SIZE).to_a
      @more_markets = @markets.size > PAGE_SIZE
      @markets = @markets.first(PAGE_SIZE)
      rewards = Current.user.ledger_entries.creator_reward.where(market_id: Current.user.created_markets.select(:id))
      @total_creator_rewards = rewards.sum(:amount)
      @creator_rewards = rewards.where(market_id: @markets.map(&:id)).group(:market_id).sum(:amount)
    end

    def new
      @market = Current.user.created_markets.build(betting_window_minutes: 15, freeze_at: 0)
      build_blank_outcomes
    end

    def create
      @market = Current.user.created_markets.build(market_params)
      @market.sealed_answer_label = sealed_answer_label
      if @market.save
        redirect_to studio_markets_path, notice: "Your market is live! Betting closes #{helpers.time_ago_in_words(@market.locks_at)} from now."
      else
        build_blank_outcomes
        render :new, status: :unprocessable_entity
      end
    end

    def lock
      result = Markets::Lock.call(market: @market)
      next_step = @market.sealed_winner ? "The sealed result will settle automatically." : "Declare the result once the play is over."
      redirect_with result, notice: "Betting is locked on “#{@market.question}”. #{next_step}"
    end

    def resolve
      result = Markets::Resolve.call(market: @market, winning_outcome_id: params[:winning_outcome_id])
      redirect_with result, notice: -> { "Result declared: #{@market.winning_outcome.label}. Payouts sent!" }
    end

    def cancel
      result = Markets::Cancel.call(market: @market)
      redirect_with result, notice: "“#{@market.question}” was cancelled and every stake was refunded."
    end

    private
      def set_market
        @market = Current.user.created_markets.find(params[:id])
      end

      def market_params
        params.expect(market: [ :question, :description, :video_url, :freeze_at, :betting_window_minutes,
                                outcomes_attributes: [ [ :label ] ] ])
      end

      def sealed_answer_label
        index = params.dig(:market, :sealed_answer).to_s
        params.dig(:market, :outcomes_attributes, index, :label).to_s
      end

      def build_blank_outcomes
        (Market::MAX_OUTCOMES - @market.outcomes.size).times { @market.outcomes.build }
      end

      def redirect_with(result, notice:)
        if result.success?
          redirect_to studio_markets_path, notice: notice.respond_to?(:call) ? notice.call : notice, status: :see_other
        else
          redirect_to studio_markets_path, alert: result.error, status: :see_other
        end
      end
  end
end
