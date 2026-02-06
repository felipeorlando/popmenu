require "rails_helper"

RSpec.describe "Api::V1::MenuItems", type: :request do
  let!(:menu) { create(:menu) }

  describe "GET /api/v1/menus/:menu_id/menu_items" do
    it "returns items for the menu" do
      create(:menu_item, menu: menu, name: "Burger", price: 9.0)
      create(:menu_item, menu: menu, name: "Salad", price: 5.0)

      get "/api/v1/menus/#{menu.id}/menu_items", as: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json.length).to eq(2)
    end
  end

  describe "POST /api/v1/menus/:menu_id/menu_items" do
    it "creates a menu item" do
      expect {
        post "/api/v1/menus/#{menu.id}/menu_items",
          params: { menu_item: { name: "Fries", price: 4.50 } }, as: :json
      }.to change(MenuItem, :count).by(1)

      expect(response).to have_http_status(:created)
      json = JSON.parse(response.body)
      expect(json["name"]).to eq("Fries")
      expect(json["price"]).to eq("4.5")
    end

    it "returns errors for invalid params" do
      post "/api/v1/menus/#{menu.id}/menu_items",
        params: { menu_item: { name: "", price: -1 } }, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "PATCH /api/v1/menu_items/:id" do
    it "updates the menu item" do
      item = create(:menu_item, menu: menu, name: "Old", price: 5.0)

      patch "/api/v1/menu_items/#{item.id}",
        params: { menu_item: { name: "New", price: 7.0 } }, as: :json

      expect(response).to have_http_status(:ok)
      item.reload
      expect(item.name).to eq("New")
      expect(item.price).to eq(7.0)
    end
  end

  describe "DELETE /api/v1/menu_items/:id" do
    it "deletes the menu item" do
      item = create(:menu_item, menu: menu)

      expect {
        delete "/api/v1/menu_items/#{item.id}", as: :json
      }.to change(MenuItem, :count).by(-1)

      expect(response).to have_http_status(:no_content)
    end
  end
end
