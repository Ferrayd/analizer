class Region < ApplicationRecord
  validates :name, :code, presence: true
  validates :code, uniqueness: true

  has_many :data_records
  has_many :week_data
end
