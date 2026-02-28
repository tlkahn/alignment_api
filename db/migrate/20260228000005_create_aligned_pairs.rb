class CreateAlignedPairs < ActiveRecord::Migration[8.0]
  def change
    create_table :aligned_pairs do |t|
      t.references :alignment, null: false, foreign_key: true
      t.integer :position, null: false
      t.text :text_from, null: false
      t.text :text_to, null: false
      t.string :alignment_type, null: false

      t.timestamps
    end

    add_index :aligned_pairs, [:alignment_id, :position], unique: true

    # Full-text search vector column
    reversible do |dir|
      dir.up do
        execute <<-SQL
          ALTER TABLE aligned_pairs
          ADD COLUMN search_vector tsvector
          GENERATED ALWAYS AS (
            to_tsvector('simple', coalesce(text_from, '') || ' ' || coalesce(text_to, ''))
          ) STORED;
        SQL

        execute "CREATE INDEX index_aligned_pairs_on_search_vector ON aligned_pairs USING gin(search_vector)"
        execute "CREATE INDEX index_aligned_pairs_on_text_from_trigram ON aligned_pairs USING gin(text_from gin_trgm_ops)"
        execute "CREATE INDEX index_aligned_pairs_on_text_to_trigram ON aligned_pairs USING gin(text_to gin_trgm_ops)"
      end

      dir.down do
        remove_index :aligned_pairs, name: :index_aligned_pairs_on_text_to_trigram
        remove_index :aligned_pairs, name: :index_aligned_pairs_on_text_from_trigram
        remove_index :aligned_pairs, name: :index_aligned_pairs_on_search_vector
        execute "ALTER TABLE aligned_pairs DROP COLUMN search_vector"
      end
    end
  end
end
