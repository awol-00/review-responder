class ReviewsController < ApplicationController
  before_action :find_review

  def approve
    if @review.posted?
      redirect_to success_path(already: true)
      return
    end

    post_to_google!(@review.draft_response)
    redirect_to success_path
  rescue GoogleBusinessClient::ApiError => e
    Rails.logger.error("[approve] post failed: #{e.message}")
    redirect_to root_path, alert: "The response could not be posted to Google. Please try again."
  end

  def edit
  end

  def update
    response_text = params[:response]&.strip

    if response_text.blank?
      flash.now[:alert] = "Response cannot be empty."
      render :edit, status: :unprocessable_entity
      return
    end

    if @review.posted?
      redirect_to success_path(already: true)
      return
    end

    post_to_google!(response_text)
    @review.update!(draft_response: response_text)
    redirect_to success_path
  rescue GoogleBusinessClient::ApiError => e
    Rails.logger.error("[update] post failed: #{e.message}")
    flash.now[:alert] = "Failed to post response to Google. Please try again."
    render :edit, status: :unprocessable_entity
  end

  private

  def find_review
    @review = PendingReview.includes(:dealer).find_by!(approval_token: params[:token])
    @dealer = @review.dealer
  rescue ActiveRecord::RecordNotFound
    redirect_to root_path, alert: "Review not found or link has expired."
  end

  def post_to_google!(comment)
    dealer = @review.dealer

    # Refresh access token
    begin
      token_data = GoogleBusinessClient.refresh_token(refresh_token: dealer.google_refresh_token)
      dealer.update!(google_access_token: token_data["access_token"])
    rescue GoogleBusinessClient::ApiError => e
      Rails.logger.error("[reviews] token refresh failed: #{e.message}")
    end

    client = GoogleBusinessClient.new(access_token: dealer.google_access_token)
    client.post_reply(@review.review_id, comment)

    @review.update!(status: "posted", posted_at: Time.current)
  end
end
