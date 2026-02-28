class CreateDocuments < ActiveRecord::Migration[8.0]
  def change
    create_table :documents do |t|
      t.string :lang, null: false
      t.string :name, null: false
      t.text :raw_content
      t.integer :sentences_count, default: 0, null: false

      t.timestamps
    end
  end
end
