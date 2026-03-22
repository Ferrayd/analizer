class Upload < ApplicationRecord
  validates :vote_date, presence: true

  has_many :data_records
end
