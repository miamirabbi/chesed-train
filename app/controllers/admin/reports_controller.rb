module Admin
  class ReportsController < CheckRoleController
    def users_report
      @users = User.order(:last_name)
      @events_created = Event.group(:owner_id).count
      @volunteered_events = VolunteerEvent.group(:user_id).count
      @volunteer_slots = Selection.where.not(volunteer_id: nil).group(:volunteer_id).count
      EventDate.where.not(volunteer_id: nil).group(:volunteer_id).count.each { |id, n| @volunteer_slots[id] = @volunteer_slots[id].to_i + n }

      respond_to do |format|
        format.xlsx do
          response.headers['Content-Disposition'] = 'attachment; filename="users_report.xlsx"'
        end
      end
    end

    def ads_report
      @ads = AdReports.all

      respond_to do |format|
        format.xlsx do
          response.headers['Content-Disposition'] = 'attachment; filename="ads_report.xlsx"'
        end
      end
    end

    def events_report
      @events = EventReports.all

      respond_to do |format|
        format.xlsx do
          response.headers['Content-Disposition'] = 'attachment; filename="events_report.xlsx"'
        end
      end
    end

    def potluck_events_report
      @events = EventReports.where(event_type: 'Potluck')

      respond_to do |format|
        format.xlsx do
          response.headers['Content-Disposition'] = 'attachment; filename="potluck_events_report.xlsx"'
        end
      end
    end

    def chesed_events_report
      @events = EventReports.where(event_type: 'ChesedTrain')

      respond_to do |format|
        format.xlsx do
          response.headers['Content-Disposition'] = 'attachment; filename="chesed_train_events_report.xlsx"'
        end
      end
    end
  end
end
