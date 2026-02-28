class CreatePairRevisions < ActiveRecord::Migration[8.0]
  def change
    create_table :pair_revisions do |t|
      t.references :aligned_pair, null: false, foreign_key: true
      t.text :text_from_was
      t.text :text_to_was
      t.string :alignment_type_was
      t.string :change_reason

      t.timestamps
    end
  end
end
