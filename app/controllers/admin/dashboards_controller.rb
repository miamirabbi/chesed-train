module Admin
  class DashboardsController < CheckRoleController
    layout 'admin_application'
    add_breadcrumb 'Home', :admin_dashboard_path

    def show
      @events = filter_events_by_guest(Event.where(status: :opened))
    end

    private

    def guest_filter
      params[:show].presence_in(%w[members guests])
    end

    def filter_events_by_guest(scope)
      scope = scope.left_joins(:owner).includes(:owner)
      case guest_filter
      when 'members' then scope.where(users: { guest: [false, nil] })
      when 'guests' then scope.where(users: { guest: true })
      else scope
      end
    end

    def filter_users_by_guest(scope)
      case guest_filter
      when 'members' then scope.where(guest: [false, nil])
      when 'guests' then scope.where(guest: true)
      else scope
      end
    end
  end
end
