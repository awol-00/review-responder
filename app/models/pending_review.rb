class PendingReview < ApplicationRecord
  belongs_to :dealer

  validates :review_id, presence: true, uniqueness: true
  validates :draft_response, presence: true
  validates :status, inclusion: { in: %w[pending posted] }
  validates :star_rating, inclusion: { in: 1..5 }, allow_nil: true
  validates :approval_token, presence: true, uniqueness: true

  before_validation :generate_approval_token, on: :create

  scope :pending, -> { where(status: "pending") }

  def posted?
    status == "posted"
  end

  def star_display
    filled = star_rating || 0
    ("\u2605" * filled) + ("\u2606" * (5 - filled))
  end

  private

  def generate_approval_token
    self.approval_token ||= SecureRandom.uuid
  end
end
