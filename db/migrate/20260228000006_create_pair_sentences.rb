class CreatePairSentences < ActiveRecord::Migration[8.0]
  def change
    create_table :pair_sentences do |t|
      t.references :aligned_pair, null: false, foreign_key: true
      t.references :sentence, null: false, foreign_key: true
      t.string :direction, null: false
      t.integer :ordinal, null: false, default: 0

      t.timestamps
    end

    add_index :pair_sentences, [:aligned_pair_id, :direction, :ordinal], unique: true,
              name: "index_pair_sentences_on_pair_direction_ordinal"
  end
end
