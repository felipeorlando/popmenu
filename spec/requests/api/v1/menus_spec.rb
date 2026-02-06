require "rails_helper"

RSpec.describe "Api::V1::Menus", type: :request do
  let!(:restaurant) { create(:restaurant) }

  describe "GET /api/v1/restaurants/:restaurant_id/menus" do
    it "returns menus for the restaurant" do
      menu = create(:menu, restaurant: restaurant, name: "lunch")
      item = create(:menu_item, name: "Salad")
      create(:menu_menu_item, menu: menu, menu_item: item, price: 5.0)

      get "/api/v1/restaurants/#{restaurant.id}/menus", as: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json.length).to eq(1)
      expect(json.first["menu_items"].first["price"]).to eq("5.0")
    end
  end

  describe "GET /api/v1/restaurants/:restaurant_id/menus/:id" do
    it "returns the menu with items" do
      menu = create(:menu, restaurant: restaurant, name: "dinner")

      get "/api/v1/restaurants/#{restaurant.id}/menus/#{menu.id}", as: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["name"]).to eq("dinner")
    end
  end

  describe "POST /api/v1/restaurants/:restaurant_id/menus" do
    it "creates a menu for the restaurant" do
      expect {
        post "/api/v1/restaurants/#{restaurant.id}/menus",
          params: { menu: { name: "brunch" } }, as: :json
      }.to change(Menu, :count).by(1)

      expect(response).to have_http_status(:created)
    end
  end

  describe "PATCH /api/v1/restaurants/:restaurant_id/menus/:id" do
    it "updates the menu" do
      menu = create(:menu, restaurant: restaurant, name: "old")

      patch "/api/v1/restaurants/#{restaurant.id}/menus/#{menu.id}",
        params: { menu: { name: "new" } }, as: :json

      expect(response).to have_http_status(:ok)
      expect(menu.reload.name).to eq("new")
    end
  end

  describe "DELETE /api/v1/restaurants/:restaurant_id/menus/:id" do
    it "deletes the menu" do
      menu = create(:menu, restaurant: restaurant)

      expect {
        delete "/api/v1/restaurants/#{restaurant.id}/menus/#{menu.id}", as: :json
      }.to change(Menu, :count).by(-1)

      expect(response).to have_http_status(:no_content)
    end
  end
end
