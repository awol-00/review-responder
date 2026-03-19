class ReviewMailerPreview < ActionMailer::Preview
  def approval_email
    dealer = Dealer.new(
      id: 1,
      dealership_name: "Sunrise Toyota",
      email: "test@sunrisetoyota.com"
    )
    review = PendingReview.new(
      id: 1,
      dealer: dealer,
      reviewer_name: "Jane Smith",
      star_rating: 4,
      review_text: "Great service! The team was very helpful and got my car fixed quickly.",
      draft_response: "Thank you so much for your kind words, Jane! We're thrilled to hear that our team provided you with great service. We look forward to seeing you again!\n\n— Sunrise Toyota",
      approval_token: "preview-token-123"
    )

    ReviewMailer.approval_email(review)
  end
end
