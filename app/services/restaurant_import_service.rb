class RestaurantImportService
  attr_reader :logs

  def initialize(json_data)
    @data = json_data
    @logs = []
  end

  def call
    restaurants = @data["restaurants"]
    raise ArgumentError, "missing restaurants key" unless restaurants.is_a?(Array)

    restaurants.each do |restaurant_data|
      import_restaurant(restaurant_data)
    end

    @logs
  end

  private

  def import_restaurant(restaurant_data)
    ActiveRecord::Base.transaction do
      restaurant = Restaurant.find_or_create_by!(name: restaurant_data["name"])

      menus = restaurant_data["menus"] || []
      menus.each do |menu_data|
        import_menu(restaurant, menu_data)
      end
    end
  rescue StandardError => e
    Rails.logger.error("Failed to import restaurant '#{restaurant_data['name']}': #{e.message}")
    log_entry(
      restaurant: restaurant_data["name"],
      menu: nil,
      menu_item: nil,
      price: nil,
      status: "failed",
      errors: [e.message]
    )
  end

  def import_menu(restaurant, menu_data)
    menu = restaurant.menus.find_or_create_by!(name: menu_data["name"])
    items = menu_data["menu_items"] || menu_data["dishes"] || []

    seen_names = Set.new
    items.each do |item_data|
      next if seen_names.include?(item_data["name"])
      seen_names.add(item_data["name"])

      import_item(restaurant, menu, item_data)
    end
  end

  def import_item(restaurant, menu, item_data)
    menu_item = MenuItem.find_or_create_by!(name: item_data["name"])
    price = item_data["price"]

    menu_menu_item = menu.menu_menu_items.find_or_initialize_by(menu_item: menu_item)
    menu_menu_item.price = price
    menu_menu_item.save!

    Rails.logger.info("Imported '#{item_data['name']}' on '#{menu.name}' at #{restaurant.name}")
    log_entry(
      restaurant: restaurant.name,
      menu: menu.name,
      menu_item: item_data["name"],
      price: price,
      status: "success",
      errors: []
    )
  rescue StandardError => e
    Rails.logger.warn("Failed to import item '#{item_data['name']}': #{e.message}")
    log_entry(
      restaurant: restaurant.name,
      menu: menu.name,
      menu_item: item_data["name"],
      price: item_data["price"],
      status: "failed",
      errors: [e.message]
    )
    raise e
  end

  def log_entry(restaurant:, menu:, menu_item:, price:, status:, errors:)
    @logs << {
      restaurant: restaurant,
      menu: menu,
      menu_item: menu_item,
      price: price,
      status: status,
      errors: errors
    }
  end
end
