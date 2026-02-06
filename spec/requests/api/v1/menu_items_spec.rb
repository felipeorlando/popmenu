require "rails_helper"

RSpec.describe "Api::V1::MenuItems", type: :request do
  let!(:restaurant) { create(:restaurant) }
  let!(:menu) { create(:menu, restaurant: restaurant) }

  describe "POST /api/v1/restaurants/:restaurant_id/menus/:menu_id/menu_items" do
    it "creates a new menu item and adds it to the menu" do
      expect {
        post "/api/v1/restaurants/#{restaurant.id}/menus/#{menu.id}/menu_items",
          params: { menu_item: { name: "Burger", price: 9.0 } }, as: :json
      }.to change(MenuItem, :count).by(1)
        .and change(MenuMenuItem, :count).by(1)

      expect(response).to have_http_status(:created)
      json = JSON.parse(response.body)
      expect(json["name"]).to eq("Burger")
      expect(json["price"]).to eq("9.0")
    end

    it "reuses existing menu item by name" do
      create(:menu_item, name: "Burger")

      expect {
        post "/api/v1/restaurants/#{restaurant.id}/menus/#{menu.id}/menu_items",
          params: { menu_item: { name: "Burger", price: 15.0 } }, as: :json
      }.to change(MenuItem, :count).by(0)
        .and change(MenuMenuItem, :count).by(1)

      expect(response).to have_http_status(:created)
    end

    it "rejects items without a name" do
      post "/api/v1/restaurants/#{restaurant.id}/menus/#{menu.id}/menu_items",
        params: { menu_item: { name: "", price: 5.0 } }, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "DELETE /api/v1/restaurants/:restaurant_id/menus/:menu_id/menu_items/:id" do
    it "removes the item from the menu but keeps the menu item record" do
      item = create(:menu_item, name: "Fries")
      create(:menu_menu_item, menu: menu, menu_item: item, price: 4.0)

      expect {
        delete "/api/v1/restaurants/#{restaurant.id}/menus/#{menu.id}/menu_items/#{item.id}", as: :json
      }.to change(MenuMenuItem, :count).by(-1)
        .and change(MenuItem, :count).by(0)

      expect(response).to have_http_status(:no_content)
    end
  end
end
