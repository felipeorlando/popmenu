class ChangeMenusRestaurantIdNotNull < ActiveRecord::Migration[8.1]
  def change
    change_column_null :menus, :restaurant_id, false
  end
end
