class Dealer < ApplicationRecord
  has_many :pending_reviews, dependent: :destroy

  validates :dealership_name, presence: true
  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }

  normalizes :email, with: ->(email) { email.strip.downcase }

  def google_connected?
    google_location_id.present? && google_refresh_token.present?
  end
end
