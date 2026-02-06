class CreateRestaurantsAndRefactorMenus < ActiveRecord::Migration[8.1]
  def change
    create_table :restaurants do |t|
      t.string :name, null: false
      t.timestamps
    end
    add_index :restaurants, :name, unique: true

    add_reference :menus, :restaurant, null: true, foreign_key: true

    create_table :menu_menu_items do |t|
      t.references :menu, null: false, foreign_key: true
      t.references :menu_item, null: false, foreign_key: true
      t.decimal :price, precision: 10, scale: 2, null: false
      t.timestamps
    end
    add_index :menu_menu_items, %i[menu_id menu_item_id], unique: true

    remove_column :menu_items, :price, :decimal
    remove_reference :menu_items, :menu, foreign_key: true
    add_index :menu_items, :name, unique: true
  end
end
