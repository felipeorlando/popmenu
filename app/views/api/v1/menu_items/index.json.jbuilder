json.array! @menu_items do |item|
  json.extract! item, :id, :name, :price, :created_at, :updated_at
end
