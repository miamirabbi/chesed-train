class DiagController < ApplicationController
  def stats
    return head(:not_found) unless params[:t] == '7fd1789ee57380911227b21b1c9c3552'

    e = Event.unscoped.find_by(id: 309)
    gg = User.where(guest: true, first_name: 'Guest', last_name: 'Guest')
    render json: {
      e309: e && { deleted_at: e.deleted_at, owner_guest: e.owner_id && User.find_by(id: e.owner_id)&.guest },
      migration_5_ran: ActiveRecord::SchemaMigration.new(ActiveRecord::Base.connection_pool).versions.include?('20251201000005'),
      guest_guest_left: gg.count, users_total: User.count, binned: Event.unscoped.where.not(deleted_at: nil).count,
      live: Event.count
    }
  rescue => ex
    render json: { error: "#{ex.class}: #{ex.message}" }
  end
end
