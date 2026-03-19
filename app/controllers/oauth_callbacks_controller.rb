class OauthCallbacksController < ApplicationController
  def redirect
    dealer_id = params[:dealer_id]
    unless dealer_id.present?
      redirect_to root_path, alert: "Something went wrong. Please try again."
      return
    end

    oauth_url = "https://accounts.google.com/o/oauth2/v2/auth?" + {
      client_id: ENV.fetch("GOOGLE_CLIENT_ID"),
      redirect_uri: ENV.fetch("GOOGLE_REDIRECT_URI"),
      response_type: "code",
      scope: "https://www.googleapis.com/auth/business.manage",
      access_type: "offline",
      prompt: "consent",
      state: dealer_id
    }.to_query

    redirect_to oauth_url, allow_other_host: true
  end

  def callback
    if params[:error].present? || params[:code].blank?
      redirect_to root_path, alert: "Google authorization was cancelled. Please try again."
      return
    end

    dealer = Dealer.find_by(id: params[:state])
    unless dealer
      redirect_to root_path, alert: "The connection was interrupted. Please start over."
      return
    end

    # 1. Exchange code for tokens
    token_data = GoogleBusinessClient.exchange_code(code: params[:code])
    access_token = token_data["access_token"]
    refresh_token = token_data["refresh_token"]

    # 2. Discover accounts & first location
    client = GoogleBusinessClient.new(access_token: access_token)
    accounts = client.list_accounts

    if accounts.empty?
      redirect_to root_path, alert: "No Google Business Profile accounts were found."
      return
    end

    account_id = accounts.first["name"]
    locations = client.list_locations(account_id)
    location_id = locations.first&.dig("name")

    # 3. Update dealer record
    dealer.update!(
      google_access_token: access_token,
      google_refresh_token: refresh_token,
      google_account_id: account_id,
      google_location_id: location_id
    )

    session[:dealer_id] = dealer.id

    if location_id.blank?
      redirect_to root_path, alert: "No business locations were found. Please verify your Google Business Profile is set up."
    else
      redirect_to root_path, notice: "Google Business Profile connected successfully."
    end
  rescue GoogleBusinessClient::ApiError => e
    Rails.logger.error("[oauth_callback] #{e.message} #{e.body}")
    redirect_to root_path, alert: "Could not complete Google authorization. Please try again."
  end
end
