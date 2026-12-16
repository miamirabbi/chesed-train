module Admin
  class RecycleBinController < DashboardsController
    add_breadcrumb 'Recycle Bin', :admin_recycle_bin_index_path
    before_action :set_event, only: %i[restore destroy]

    def index
      @events = Event.unscoped.where.not(deleted_at: nil).order(deleted_at: :desc)
    end

    def restore
      @event.update_column(:deleted_at, nil)
      redirect_to admin_recycle_bin_index_path, notice: "#{@event.name} restored", status: :see_other
    end

    def destroy
      name = @event.name
      Event.purge!(@event.id)
      redirect_to admin_recycle_bin_index_path, notice: "#{name} permanently deleted", status: :see_other
    rescue ActiveRecord::InvalidForeignKey => e
      Rails.logger.error("[recycle bin delete] #{e.message}")
      redirect_to admin_recycle_bin_index_path, notice: 'Could not delete: other records still point to it', status: :see_other
    end

    def empty
      deleted = 0
      failed = 0
      Event.unscoped.where.not(deleted_at: nil).pluck(:id).each do |id|
        Event.purge!(id)
        deleted += 1
      rescue StandardError => e
        failed += 1
        Rails.logger.error("[recycle bin empty] #{id}: #{e.message}")
      end
      notice = "#{deleted} permanently deleted"
      notice += ", #{failed} could not be deleted" if failed.positive?
      redirect_to admin_recycle_bin_index_path, notice: notice, status: :see_other
    end

    private

    def set_event
      @event = Event.unscoped.where.not(deleted_at: nil).find(params[:id])
    end
  end
end
