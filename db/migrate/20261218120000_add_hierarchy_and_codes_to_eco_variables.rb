# Agrega a las coberturas (eco_variables) su jerarquía de grupos (acordeones del front), el código
# CLC, el valor de la clase en el raster, el nombre en inglés y las descripciones.
#
# Solo cambia la estructura. Los datos se cargan con db/scripts/20261218_eco_variables_metadata.sql.
class AddHierarchyAndCodesToEcoVariables < ActiveRecord::Migration[7.2]
  def change
    # Tipos iguales a los del script SQL (id serial e integer, como el resto de tablas), para que
    # schema.rb quede igual se aplique la migración o el script.
    create_table :eco_variable_groups, id: :serial, if_not_exists: true do |t|
      t.integer :code, null: false, index: { unique: true }
      t.string :name, limit: 255, null: false
      t.string :name_en, limit: 255
      t.text :description
      t.text :description_en
      t.integer :parent_id, index: true
      t.timestamps default: -> { "now()" }
    end
    add_foreign_key :eco_variable_groups, :eco_variable_groups, column: :parent_id, if_not_exists: true

    add_column :eco_variables, :code, :integer, if_not_exists: true
    add_column :eco_variables, :layer_value, :integer, if_not_exists: true
    add_column :eco_variables, :name_en, :string, limit: 255, if_not_exists: true
    add_column :eco_variables, :description, :text, if_not_exists: true
    add_column :eco_variables, :description_en, :text, if_not_exists: true
    add_column :eco_variables, :eco_variable_group_id, :integer, if_not_exists: true
    add_index :eco_variables, :eco_variable_group_id, if_not_exists: true
    add_foreign_key :eco_variables, :eco_variable_groups, if_not_exists: true
    add_index :eco_variables, :code, unique: true, if_not_exists: true
    add_index :eco_variables, :layer_value, unique: true, if_not_exists: true
  end
end
