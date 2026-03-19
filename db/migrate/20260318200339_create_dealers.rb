class CreateDealers < ActiveRecord::Migration[8.1]
  def change
    create_table :dealers do |t|
      t.string :dealership_name, null: false
      t.string :email, null: false
      t.text :google_access_token
      t.text :google_refresh_token
      t.string :google_account_id
      t.string :google_location_id

      t.timestamps
    end
  end
end
