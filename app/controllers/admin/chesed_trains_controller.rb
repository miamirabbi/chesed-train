module Admin
  class ChesedTrainsController < DashboardsController
    before_action :find_chesed_train, except: [:index]

    def index
      @events = filter_events_by_guest(Event.where(status: :opened, type: 'ChesedTrain'))
      @type = 'chesed'
    end

    def show
      add_breadcrumb @event.name
    end

    private

    def find_chesed_train
      @event = Event.friendly.find(params[:id])
    end
  end
end
