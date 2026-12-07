class Donation < ApplicationRecord
  belongs_to :event, optional: true
end
