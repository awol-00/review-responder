class CheckReviewsJob < ApplicationJob
  queue_as :default

  def perform
    processed = 0
    errors = []

    Dealer.where.not(google_location_id: [ nil, "" ], google_refresh_token: [ nil, "" ]).find_each do |dealer|
      count = process_dealer(dealer)
      processed += count
    rescue => e
      Rails.logger.error("[CheckReviewsJob] dealer #{dealer.id}: #{e.message}")
      errors << { dealer_id: dealer.id, error: e.message }
    end

    Rails.logger.info("[CheckReviewsJob] processed=#{processed} errors=#{errors.size}")
  end

  private

  def process_dealer(dealer)
    # 1. Refresh access token
    token_data = GoogleBusinessClient.refresh_token(refresh_token: dealer.google_refresh_token)
    access_token = token_data["access_token"]
    dealer.update!(google_access_token: access_token)

    # 2. Fetch reviews
    client = GoogleBusinessClient.new(access_token: access_token)
    reviews = client.fetch_reviews(dealer.google_location_id)

    count = 0
    reviews.each do |review|
      # Skip already-replied reviews
      next if review["reviewReply"].present?

      review_resource_name = review["name"]
      # Skip if already in our DB
      next if PendingReview.exists?(review_id: review_resource_name)

      star_rating = GoogleBusinessClient.star_rating_to_number(review["starRating"])
      reviewer_name = review.dig("reviewer", "displayName")&.strip.presence || "A Google User"
      review_text = review["comment"]&.strip.presence

      # 3. Generate draft via Claude
      draft = DraftGenerator.new(
        dealership_name: dealer.dealership_name,
        reviewer_name: reviewer_name,
        star_rating: star_rating,
        review_text: review_text
      ).call

      # 4. Create pending review
      pending = dealer.pending_reviews.create!(
        review_id: review_resource_name,
        reviewer_name: reviewer_name,
        star_rating: star_rating,
        review_text: review_text,
        draft_response: draft
      )

      # 5. Send approval email
      ReviewMailer.approval_email(pending).deliver_later
      pending.update!(email_sent_at: Time.current)
      count += 1
    rescue => e
      Rails.logger.error("[CheckReviewsJob] review error: #{e.message}")
    end

    count
  end
end
