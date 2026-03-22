class CreateUploads < ActiveRecord::Migration[7.2]
  def change
    create_table :uploads do |t|
      t.date :vote_date, null: false
      t.datetime :processed_at
      t.string :file_name

      t.timestamps
    end
  end
end
