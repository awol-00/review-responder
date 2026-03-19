class CreatePendingReviews < ActiveRecord::Migration[8.1]
  def change
    create_table :pending_reviews do |t|
      t.references :dealer, null: false, foreign_key: true
      t.string :review_id, null: false
      t.string :reviewer_name
      t.integer :star_rating
      t.text :review_text
      t.text :draft_response, null: false
      t.string :status, null: false, default: "pending"
      t.string :approval_token, null: false
      t.datetime :email_sent_at
      t.datetime :posted_at

      t.timestamps
    end

    add_index :pending_reviews, :review_id, unique: true
    add_index :pending_reviews, :approval_token, unique: true
  end
end
