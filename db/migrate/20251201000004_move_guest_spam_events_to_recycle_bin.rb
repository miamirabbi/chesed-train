class MoveGuestSpamEventsToRecycleBin < ActiveRecord::Migration[7.1]
  def up
    execute <<~SQL
      UPDATE events SET deleted_at = NOW()
      WHERE deleted_at IS NULL
        AND COALESCE(total_donated, 0) = 0
        AND owner_id IN (SELECT id FROM users WHERE guest = true AND first_name = 'Guest' AND last_name = 'Guest')
        AND id NOT IN (SELECT potluck_id FROM selections WHERE volunteer_id IS NOT NULL AND potluck_id IS NOT NULL)
        AND id NOT IN (SELECT chesed_train_id FROM event_dates WHERE volunteer_id IS NOT NULL AND chesed_train_id IS NOT NULL)
        AND id NOT IN (SELECT ed.chesed_train_id FROM selections s JOIN event_dates ed ON ed.id = s.event_date_id WHERE s.volunteer_id IS NOT NULL AND ed.chesed_train_id IS NOT NULL)
    SQL
  end

  def down; end
end
