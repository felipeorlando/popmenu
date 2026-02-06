require "rails_helper"

RSpec.describe "Api::V1::Restaurants", type: :request do
  describe "GET /api/v1/restaurants" do
    it "returns all restaurants with nested menus and items" do
      restaurant = create(:restaurant, name: "Poppo's Cafe")
      menu = create(:menu, name: "lunch", restaurant: restaurant)
      item = create(:menu_item, name: "Burger")
      create(:menu_menu_item, menu: menu, menu_item: item, price: 9.0)

      get "/api/v1/restaurants", as: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json.length).to eq(1)
      expect(json.first["name"]).to eq("Poppo's Cafe")
      expect(json.first["menus"].first["menu_items"].first["name"]).to eq("Burger")
    end
  end

  describe "GET /api/v1/restaurants/:id" do
    it "returns the restaurant" do
      restaurant = create(:restaurant, name: "Test Place")

      get "/api/v1/restaurants/#{restaurant.id}", as: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["name"]).to eq("Test Place")
    end

    it "returns 404 for non-existent restaurant" do
      get "/api/v1/restaurants/999", as: :json
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "POST /api/v1/restaurants" do
    it "creates a restaurant" do
      expect {
        post "/api/v1/restaurants", params: { restaurant: { name: "New Place" } }, as: :json
      }.to change(Restaurant, :count).by(1)

      expect(response).to have_http_status(:created)
    end

    it "rejects duplicate names" do
      create(:restaurant, name: "Taken")
      post "/api/v1/restaurants", params: { restaurant: { name: "Taken" } }, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "PATCH /api/v1/restaurants/:id" do
    it "updates the restaurant" do
      restaurant = create(:restaurant, name: "Old")

      patch "/api/v1/restaurants/#{restaurant.id}",
        params: { restaurant: { name: "New" } }, as: :json

      expect(response).to have_http_status(:ok)
      expect(restaurant.reload.name).to eq("New")
    end
  end

  describe "DELETE /api/v1/restaurants/:id" do
    it "deletes the restaurant and its menus" do
      restaurant = create(:restaurant)
      create(:menu, restaurant: restaurant)

      expect {
        delete "/api/v1/restaurants/#{restaurant.id}", as: :json
      }.to change(Restaurant, :count).by(-1)
        .and change(Menu, :count).by(-1)

      expect(response).to have_http_status(:no_content)
    end
  end
end
