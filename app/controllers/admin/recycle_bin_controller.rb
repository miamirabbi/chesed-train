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
      Event.transaction do
        @event.update_column(:deleted_at, nil)
        Event.find(@event.id).destroy!
      end
      redirect_to admin_recycle_bin_index_path, notice: "#{name} permanently deleted", status: :see_other
    rescue ActiveRecord::InvalidForeignKey => e
      Rails.logger.error("[recycle bin delete] #{e.message}")
      redirect_to admin_recycle_bin_index_path, notice: 'Could not delete: other records still point to it', status: :see_other
    end

    private

    def set_event
      @event = Event.unscoped.where.not(deleted_at: nil).find(params[:id])
    end
  end
end
