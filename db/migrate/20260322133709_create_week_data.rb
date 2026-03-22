class CreateWeekData < ActiveRecord::Migration[7.2]
  def change
    create_table :week_data do |t|
      t.references :region, null: false, foreign_key: true
      t.date :start_of_week
      t.date :end_of_week
      t.integer :total_loaded_count, default: 0
      t.integer :total_ballot_not_count, default: 0
      t.integer :total_numeric_value_count, default: 0

      t.timestamps
    end
  end
end
