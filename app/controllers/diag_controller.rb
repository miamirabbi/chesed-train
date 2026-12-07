class DiagController < ApplicationController
  allow_unauthenticated_access if respond_to?(:allow_unauthenticated_access)

  def payment
    return head(:not_found) unless params[:t] == '62c48fc5edbe7a736e2b215b55d607aa'

    pi = params[:pi].to_s
    sessions = Stripe::Checkout::Session.list(payment_intent: pi, limit: 1).data
    meta = sessions.first&.metadata.to_h
    event_id = meta[:event_id] || meta['event_id']
    event = Event.unscoped.find_by(id: event_id) if event_id
    render json: { sessions: sessions.size, metadata: meta, created: sessions.first&.created,
                   event_exists: event.present?, event_name: event&.name, event_type: event&.type,
                   event_status: event&.status, max_event_id: Event.maximum(:id) }
  rescue => e
    render json: { error: "#{e.class}: #{e.message}" }
  end
end
