class CreateMenusAndMenuItems < ActiveRecord::Migration[8.1]
  def change
    create_table :menus do |t|
      t.string :name, null: false
      t.timestamps
    end

    create_table :menu_items do |t|
      t.string :name, null: false
      t.decimal :price, precision: 10, scale: 2, null: false
      t.references :menu, null: false, foreign_key: true
      t.timestamps
    end
  end
end
