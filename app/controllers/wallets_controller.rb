class WalletsController < ApplicationController
  ACTIVITY_LIMIT = 50
  PREDICTIONS_LIMIT = 25

  def show
    @user = Current.user
    @bets_page = page_number(:bets_page)
    @activity_page = page_number(:activity_page)
    @bets = @user.bets.includes(:outcome, market: :winning_outcome).order(created_at: :desc, id: :desc)
                 .limit(PREDICTIONS_LIMIT + 1).offset((@bets_page - 1) * PREDICTIONS_LIMIT).to_a
    @more_bets = @bets.size > PREDICTIONS_LIMIT
    @bets = @bets.first(PREDICTIONS_LIMIT)
    @entries = @user.ledger_entries.includes(:market).order(created_at: :desc, id: :desc)
                    .limit(ACTIVITY_LIMIT + 1).offset((@activity_page - 1) * ACTIVITY_LIMIT).to_a
    @more_entries = @entries.size > ACTIVITY_LIMIT
    @entries = @entries.first(ACTIVITY_LIMIT)
    @bet_counts = @user.bets.group(:status).count
    @prediction_net = @user.bets.where(status: %i[won lost]).sum("payout - stake")
  end

  private
    def page_number(name)
      page = Integer(params[name].to_s, exception: false)
      page&.between?(1, 100_000) ? page : 1
    end
end
