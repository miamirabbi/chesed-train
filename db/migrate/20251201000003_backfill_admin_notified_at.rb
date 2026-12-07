class BackfillAdminNotifiedAt < ActiveRecord::Migration[7.1]
  def up
    execute "UPDATE events SET admin_notified_at = created_at WHERE admin_notified_at IS NULL AND created_at < '2026-12-08'"
  end

  def down; end
end
