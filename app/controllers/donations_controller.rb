class DonationsController < ApplicationController
  skip_before_action :verify_authenticity_token, only: [:create]
  before_action :set_event, only: [:new, :create, :setup, :update_setup]

  def new
    @event = Event.friendly.find(params[:id])
  end

  def create
    # Use custom_amount if provided, otherwise use radio button amount
    amount = if params[:custom_amount].present? && params[:custom_amount].to_i > 0
               params[:custom_amount].to_i
             else
               params[:amount].to_i
             end
    
    if amount <= 0
      redirect_to donate_chesed_train_path(@event), alert: 'Please select or enter an amount'
      return
    end

    # Create Stripe checkout session
    session = Stripe::Checkout::Session.create(
      payment_method_types: ['card'],
      line_items: [{
        price_data: {
          currency: 'usd',
          product_data: {
            name: "Donation for #{@event.name}",
            description: "Donation to help #{@event.recipent_name}"
          },
          unit_amount: amount * 100 # Convert to cents
        },
        quantity: 1
      }],
      mode: 'payment',
      success_url: "#{request.base_url}/donation-success?session_id={CHECKOUT_SESSION_ID}",
      cancel_url: donate_chesed_train_url(@event),
      metadata: {
        event_id: @event.id,
        donor_name: params[:donor_name],
        donor_email: params[:donor_email]
      }
    )

    redirect_to session.url, allow_other_host: true
  rescue Stripe::StripeError => e
    redirect_to donate_chesed_train_path(@event), alert: "Payment error: #{e.message}"
  end

  def setup
    unless current_user && @event.owner == current_user
      redirect_to chesed_train_path(@event), alert: 'Only the organizer can set up donations'
      return
    end
  end

  def update_setup
    unless current_user && @event.owner == current_user
      redirect_to chesed_train_path(@event), alert: 'Only the organizer can set up donations'
      return
    end

    goal = if params[:donation_goal] == 'other'
             params[:custom_donation_goal].to_s.delete(',$').to_i
           else
             params[:donation_goal].to_i
           end
    if goal.between?(1, 1_000_000)
      @event.update(donation_goal: goal, donations_enabled: true, total_donated: 0)
      redirect_to chesed_train_path(@event), notice: 'Donation fund has been set up!'
    else
      redirect_to setup_donation_chesed_train_path(@event), alert: 'Please select or enter a goal amount'
    end
  end

  def success
    session = Stripe::Checkout::Session.retrieve(params[:session_id].to_s)
    return redirect_to(root_path, alert: 'Invalid donation') unless session.payment_status == 'paid'

    @event = Event.unscoped.find(session.metadata['event_id'])
    @amount = session.amount_total.to_i / 100
    record_donation(session) unless Donation.exists?(stripe_session_id: session.id)
  rescue Stripe::StripeError, ActiveRecord::RecordNotFound
    redirect_to root_path, alert: 'Invalid donation'
  end

  private

  def record_donation(session)
    donor_name = session.metadata['donor_name']
    Donation.create!(event: @event, stripe_session_id: session.id, amount: @amount,
                     donor_name: donor_name, donor_email: session.metadata['donor_email'])
    @event.increment!(:total_donated, @amount)
    AdminNotifier.donation(@event, @amount, donor_name)
    notify_donation(@event.owner, donor_name)
    recipient = User.find_by(email_address: @event.recipent_email) if @event.recipent_email.present?
    notify_donation(recipient, donor_name)
  rescue ActiveRecord::RecordNotUnique
    nil
  end

  def notify_donation(user, donor_name)
    return unless user

    DonationMailer.donation_received(user, @event, @amount, donor_name).deliver_later
    TwilioService.call(user, 'donation_received', amount: @amount)
  end

  def set_event
    @event = Event.friendly.find(params[:id])
  end

end
