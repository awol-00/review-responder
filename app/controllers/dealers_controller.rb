class DealersController < ApplicationController
  def new
    if session[:dealer_id] && (@dealer = Dealer.find_by(id: session[:dealer_id]))&.google_connected?
      render :connected
    else
      @dealer = Dealer.new
    end
  end

  def create
    @dealer = Dealer.new(dealer_params)

    if @dealer.save
      session[:dealer_id] = @dealer.id
      redirect_to google_auth_path(dealer_id: @dealer.id)
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def dealer_params
    params.expect(dealer: [ :dealership_name, :email ])
  end
end
