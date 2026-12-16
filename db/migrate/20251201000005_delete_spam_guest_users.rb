class DeleteSpamGuestUsers < ActiveRecord::Migration[7.1]
  disable_ddl_transaction!

  def up
    candidates = User.where(guest: true, is_admin: false, first_name: 'Guest', last_name: 'Guest')
                     .where.not(id: Event.select(:owner_id))
    candidates.find_each do |user|
      binned = Event.unscoped.where(owner_id: user.id)
      next if binned.where('COALESCE(total_donated, 0) > 0').exists?

      binned.pluck(:id).each { |id| Event.purge!(id) }
      next if Selection.unscoped.where(volunteer_id: user.id).exists? || EventDate.unscoped.where(volunteer_id: user.id).exists?

      user.destroy!
    rescue StandardError => e
      say "skip user #{user.id}: #{e.message}"
    end
  end

  def down; end
end
