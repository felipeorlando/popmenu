json.array! @restaurants do |restaurant|
  json.extract! restaurant, :id, :name, :created_at, :updated_at
  json.menus restaurant.menus do |menu|
    json.extract! menu, :id, :name
    json.menu_items menu.menu_menu_items do |mmi|
      json.id mmi.menu_item.id
      json.name mmi.menu_item.name
      json.price mmi.price
    end
  end
end
