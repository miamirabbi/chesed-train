class CreateDonations < ActiveRecord::Migration[7.1]
  def change
    unless table_exists?(:donations)
      create_table :donations do |t|
        t.bigint :event_id
        t.string :stripe_session_id, null: false
        t.integer :amount, null: false
        t.string :donor_name
        t.string :donor_email
        t.timestamps
      end
      add_index :donations, :stripe_session_id, unique: true
      add_index :donations, :event_id
    end

    add_column :events, :donation_goal, :integer unless column_exists?(:events, :donation_goal)
    add_column :events, :total_donated, :integer, default: 0 unless column_exists?(:events, :total_donated)
    add_column :events, :donations_enabled, :boolean unless column_exists?(:events, :donations_enabled)
  end
end
