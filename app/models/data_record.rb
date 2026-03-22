class DataRecord < ApplicationRecord
  belongs_to :region
  belongs_to :upload

  # Можно добавить методы для подсчета
end
