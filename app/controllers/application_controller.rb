class ApplicationController < ActionController::Base
  protect_from_forgery with: :exception
  helper_method :current_user, :guest_user, :authorized, :check_owner

  def current_user
    @current_user ||= User.find session[:user_id] if session[:user_id]
  rescue StandardError
    session[:user_id] = nil
    flash[:notice] = 'Account invalid or does not exist anymore please login'
    redirect_to '/login'
  end

  def authorize
    return if current_user

    session[:user_id] = nil
    redirect_to '/login'
    flash[:danger] = 'You need to login or register to access this page'
  end

  def blocked_new_event?
    if params[:event_website].present?
      Rails.logger.info("[event spam] honeypot dropped from #{request.remote_ip}")
      redirect_to root_path
      return true
    end
    return false if current_user.present? && !current_user.guest?
    return false if verify_recaptcha

    flash.delete(:recaptcha_error)
    flash.now[:alert] = %(Please check the "I'm not a robot" box.)
    render :new, status: :unprocessable_entity
    true
  end

  def guest_user
    @guest_user ||= User.create(guest: true) do |user|
      user.first_name = 'Guest'
      user.last_name = 'Guest'
      user.email_address = "guest_#{SecureRandom.uuid}@example.com"
      user.phone_number = '305000000'
      user.area_code = '+1'
      user.password = SecureRandom.hex(10) # Random password
    end

    session[:user_id] = @guest_user.id
  end
end
