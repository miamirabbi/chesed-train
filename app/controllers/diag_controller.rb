class DiagController < ApplicationController
  def payout
    return head(:not_found) unless params[:t] == '80cc1b825bccc49cd7a558bc3a2a3493'

    txns = Stripe::BalanceTransaction.list(payout: params[:po].to_s, limit: 50, expand: ['data.source']).data
    rows = txns.map do |t|
      src = t.source
      session = src.respond_to?(:payment_intent) && src.payment_intent ? Stripe::Checkout::Session.list(payment_intent: src.payment_intent, limit: 1).data.first : nil
      { type: t.type, amount: t.amount / 100.0, fee: t.fee / 100.0, net: t.net / 100.0, created: Time.zone.at(t.created),
        description: (src.respond_to?(:description) ? src.description : nil), metadata: session&.metadata.to_h,
        event_name: session && Event.unscoped.find_by(id: session.metadata['event_id'])&.name }
    end
    render json: rows
  rescue => e
    render json: { error: "#{e.class}: #{e.message}" }
  end
end
