module Admin
  class DonationsController < DashboardsController
    add_breadcrumb 'Donations', :admin_donations_path

    def index
      @rows = []
      Stripe::Checkout::Session.list(status: 'complete', limit: 100).auto_paging_each do |s|
        event_id = s.metadata['event_id']
        next if event_id.blank? || s.payment_status != 'paid'

        @rows << { date: Time.zone.at(s.created), amount: s.amount_total.to_i / 100, event_id: event_id.to_i,
                   donor: s.metadata['donor_name'].presence || s.customer_details&.name,
                   email: s.metadata['donor_email'].presence || s.customer_details&.email,
                   payment: s.payment_intent }
        break if @rows.size >= 500
      end
      @events = Event.unscoped.where(id: @rows.map { |r| r[:event_id] }.uniq).index_by(&:id)
    rescue Stripe::StripeError => e
      @error = e.message
    end
  end
end
