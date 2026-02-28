class CreateAlignments < ActiveRecord::Migration[8.0]
  def change
    create_table :alignments do |t|
      t.references :document_from, null: false, foreign_key: { to_table: :documents }
      t.references :document_to, null: false, foreign_key: { to_table: :documents }
      t.string :lang_from, null: false
      t.string :lang_to, null: false
      t.string :name, null: false
      t.string :model_info
      t.jsonb :metadata, default: {}
      t.integer :aligned_pairs_count, default: 0, null: false

      t.timestamps
    end
  end
end
