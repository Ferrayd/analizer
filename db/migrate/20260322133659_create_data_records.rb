class CreateDataRecords < ActiveRecord::Migration[7.2]
  def change
    create_table :data_records do |t|
      t.references :region, null: false, foreign_key: true
      t.date :record_date
      t.integer :loaded_count, default: 0
      t.integer :ballot_not_count, default: 0
      t.integer :numeric_value_count, default: 0
      t.references :upload, null: false, foreign_key: true

      t.timestamps
    end
  end
end
