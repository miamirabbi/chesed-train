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
      success_url: donation_success_url(event_id: @event.id, amount: amount, donor_name: params[:donor_name]),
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
    event_id = params[:event_id]
    amount = params[:amount].to_i
    donor_name = params[:donor_name]
    
    if event_id.present? && amount > 0
      event = Event.find(event_id)
      event.increment!(:total_donated, amount)
      @event = event
      @amount = amount
      
      # Send notifications to organizer
      if event.owner.present?
        # Email notification
        DonationMailer.donation_received(event.owner, event, amount, donor_name).deliver_later
        
        # SMS notification
        TwilioService.call(event.owner, 'donation_received', amount: amount)
      end
      
      # Send notification to recipient if they have an account
      if event.recipent_email.present?
        recipient_user = User.find_by(email_address: event.recipent_email)
        if recipient_user.present?
          DonationMailer.donation_received(recipient_user, event, amount, donor_name).deliver_later
          TwilioService.call(recipient_user, 'donation_received', amount: amount)
        end
      end
    else
      redirect_to root_path, alert: 'Invalid donation'
    end
  end

  private

  def set_event
    @event = Event.friendly.find(params[:id])
  end

  def donation_success_url(params)
    base = "#{request.base_url}/donation-success?event_id=#{params[:event_id]}&amount=#{params[:amount]}"
    base += "&donor_name=#{CGI.escape(params[:donor_name])}" if params[:donor_name].present?
    base
  end
end
