class CreateSentences < ActiveRecord::Migration[8.0]
  def change
    create_table :sentences do |t|
      t.references :document, null: false, foreign_key: true
      t.integer :position, null: false
      t.text :text, null: false

      t.timestamps
    end

    add_index :sentences, [:document_id, :position], unique: true
  end
end
