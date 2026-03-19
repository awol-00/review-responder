class ReviewMailer < ApplicationMailer
  def approval_email(pending_review)
    @review = pending_review
    @dealer = pending_review.dealer
    @approve_url = approve_review_url(token: @review.approval_token)
    @edit_url = edit_review_url(token: @review.approval_token)

    mail(
      to: @dealer.email,
      from: "\"#{@dealer.dealership_name} Reviews\" <reviews@thedealercollective.com>",
      subject: "New #{@review.star_rating}-star review from #{@review.reviewer_name} — approve your response"
    )
  end
end
