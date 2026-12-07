class AdminNotifier
  FROM = '+18778459101'.freeze

  def self.sms(body)
    admins = User.where(is_admin: true).where.not(phone_number: [nil, ''])
    return if admins.empty?

    client = Twilio::REST::Client.new(Rails.application.credentials.dig(:twilio, :auth),
                                      Rails.application.credentials.dig(:twilio, :token))
    admins.each do |admin|
      client.messages.create(body: body, from: FROM, to: "#{admin.area_code.presence || '+1'}#{admin.phone_number}")
    rescue StandardError => e
      Rails.logger.error("[AdminNotifier] #{admin.id}: #{e.message}")
    end
  rescue StandardError => e
    Rails.logger.error("[AdminNotifier] #{e.class}: #{e.message}")
  end

  def self.event_created(event)
    return if event.admin_notified_at.present?

    event.update_column(:admin_notified_at, Time.current)
    label = event.is_a?(Potluck) ? 'Joint Meal' : 'Chesed Train'
    helpers = Rails.application.routes.url_helpers
    url = event.is_a?(Potluck) ? helpers.potluck_url(event, host: 'chesedtrain.com', protocol: 'https') : helpers.chesed_train_url(event, host: 'chesedtrain.com', protocol: 'https')
    sms("New #{label} created: #{event.name} by #{event.owner&.name || 'unknown'}. #{url}")
  end

  def self.donation(event, amount, donor_name)
    sms("New donation: $#{amount} for #{event.name} from #{donor_name.presence || 'a donor'}.")
  end
end
