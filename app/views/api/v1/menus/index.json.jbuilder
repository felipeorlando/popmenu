json.array! @menus do |menu|
  json.extract! menu, :id, :name, :created_at, :updated_at
  json.menu_items menu.menu_items do |item|
    json.extract! item, :id, :name, :price
  end
end
