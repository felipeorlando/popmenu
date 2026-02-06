require "rails_helper"

RSpec.describe "Api::V1::Menus", type: :request do
  describe "GET /api/v1/menus" do
    it "returns all menus with their items" do
      menu = create(:menu)
      create(:menu_item, menu: menu, name: "Burger", price: 9.0)

      get "/api/v1/menus", as: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json.length).to eq(1)
      expect(json.first["name"]).to eq(menu.name)
      expect(json.first["menu_items"].length).to eq(1)
    end
  end

  describe "GET /api/v1/menus/:id" do
    it "returns the menu with items" do
      menu = create(:menu, name: "lunch")
      create(:menu_item, menu: menu, name: "Salad", price: 5.0)

      get "/api/v1/menus/#{menu.id}", as: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["name"]).to eq("lunch")
      expect(json["menu_items"].first["name"]).to eq("Salad")
    end

    it "returns 404 for non-existent menu" do
      get "/api/v1/menus/999", as: :json

      expect(response).to have_http_status(:not_found)
    end
  end

  describe "POST /api/v1/menus" do
    it "creates a menu" do
      expect {
        post "/api/v1/menus", params: { menu: { name: "dinner" } }, as: :json
      }.to change(Menu, :count).by(1)

      expect(response).to have_http_status(:created)
      json = JSON.parse(response.body)
      expect(json["name"]).to eq("dinner")
    end

    it "returns errors for invalid params" do
      post "/api/v1/menus", params: { menu: { name: "" } }, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "PATCH /api/v1/menus/:id" do
    it "updates the menu" do
      menu = create(:menu, name: "old name")

      patch "/api/v1/menus/#{menu.id}", params: { menu: { name: "new name" } }, as: :json

      expect(response).to have_http_status(:ok)
      expect(menu.reload.name).to eq("new name")
    end
  end

  describe "DELETE /api/v1/menus/:id" do
    it "deletes the menu" do
      menu = create(:menu)

      expect {
        delete "/api/v1/menus/#{menu.id}", as: :json
      }.to change(Menu, :count).by(-1)

      expect(response).to have_http_status(:no_content)
    end
  end
end
