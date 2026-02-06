require "rails_helper"

RSpec.describe "Api::V1::Imports", type: :request do
  describe "POST /api/v1/imports" do
    it "imports data from a file upload" do
      json_content = {
        "restaurants" => [
          {
            "name" => "Poppo's Cafe",
            "menus" => [
              {
                "name" => "lunch",
                "menu_items" => [
                  { "name" => "Burger", "price" => 9.0 }
                ]
              }
            ]
          }
        ]
      }.to_json

      file = Rack::Test::UploadedFile.new(
        StringIO.new(json_content),
        "application/json",
        false,
        original_filename: "data.json"
      )

      post "/api/v1/imports", params: { file: file }

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["logs"]).to be_an(Array)
      expect(json["logs"].all? { |l| l["status"] == "success" }).to be true
    end

    it "imports data from raw json body" do
      post "/api/v1/imports",
        params: {
          restaurants: [
            {
              name: "Test Place",
              menus: [
                {
                  name: "lunch",
                  menu_items: [
                    { name: "Pasta", price: 12.0 }
                  ]
                }
              ]
            }
          ]
        }, as: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["logs"]).to be_an(Array)
      expect(json["logs"].all? { |l| l["status"] == "success" }).to be true
    end

    it "returns 422 when restaurants key is missing" do
      post "/api/v1/imports", params: {}, as: :json

      expect(response).to have_http_status(:unprocessable_content)
    end

    it "returns 422 for invalid json file" do
      file = Rack::Test::UploadedFile.new(
        StringIO.new("not valid json"),
        "application/json",
        false,
        original_filename: "bad.json"
      )

      post "/api/v1/imports", params: { file: file }

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end
end
