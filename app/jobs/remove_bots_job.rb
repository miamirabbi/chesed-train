class RemoveBotsJob < ApplicationJob
  queue_as :default

  # Only removes abandoned guest accounts that never organized or volunteered for anything.
  def perform(*_args)
    owners = Event.unscoped.select(:owner_id)
    selection_volunteers = Selection.unscoped.where.not(volunteer_id: nil).select(:volunteer_id)
    date_volunteers = EventDate.unscoped.where.not(volunteer_id: nil).select(:volunteer_id)

    User.where(guest: true, is_admin: false)
        .where('created_at < ?', 2.days.ago)
        .where.not(id: owners)
        .where.not(id: selection_volunteers)
        .where.not(id: date_volunteers)
        .find_each do |user|
      user.destroy
    rescue StandardError => e
      Rails.logger.error("Failed to destroy user #{user.id}: #{e.message}")
    end
  end
end
