class RemoveBotsJob < ApplicationJob
  queue_as :default

  # Disabled at the owner's request: no users (including guests) are ever deleted automatically.
  def perform(*_args)
    Rails.logger.info('[RemoveBotsJob] disabled - no users deleted')
  end
end
