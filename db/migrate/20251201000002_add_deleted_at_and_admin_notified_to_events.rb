class AddDeletedAtAndAdminNotifiedToEvents < ActiveRecord::Migration[7.1]
  def change
    add_column :events, :deleted_at, :datetime unless column_exists?(:events, :deleted_at)
    add_index :events, :deleted_at unless index_exists?(:events, :deleted_at)
    add_column :events, :admin_notified_at, :datetime unless column_exists?(:events, :admin_notified_at)
  end
end
