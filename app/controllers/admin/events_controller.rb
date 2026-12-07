module Admin
  class EventsController < CheckRoleController
    def destroy
      @event = Event.friendly.find(params[:id])
      @event.update_column(:deleted_at, Time.current)
      notice = 'Train moved to the Recycle Bin'
      respond_to do |format|
        format.html { redirect_to admin_dashboard_path, notice: notice, status: :see_other }
        format.js # You need a corresponding destroy.js.erb to handle the view update via AJAX
      end
    end
  end
end
