require "rails_helper"

RSpec.describe RestaurantImportService do
  let(:valid_data) do
    {
      "restaurants" => [
        {
          "name" => "Poppo's Cafe",
          "menus" => [
            {
              "name" => "lunch",
              "menu_items" => [
                { "name" => "Burger", "price" => 9.0 },
                { "name" => "Small Salad", "price" => 5.0 }
              ]
            },
            {
              "name" => "dinner",
              "menu_items" => [
                { "name" => "Burger", "price" => 15.0 },
                { "name" => "Large Salad", "price" => 8.0 }
              ]
            }
          ]
        }
      ]
    }
  end

  describe "#call" do
    it "imports restaurants, menus, and items" do
      service = described_class.new(valid_data)
      logs = service.call

      expect(Restaurant.count).to eq(1)
      expect(Menu.count).to eq(2)
      expect(MenuItem.count).to eq(3) # Burger, Small Salad, Large Salad
      expect(MenuMenuItem.count).to eq(4)
      expect(logs.count { |l| l[:status] == "success" }).to eq(4)
    end

    it "creates the same menu item once with different prices per menu" do
      described_class.new(valid_data).call

      burger = MenuItem.find_by(name: "Burger")
      lunch_price = MenuMenuItem.joins(:menu).find_by(menu_item: burger, menus: { name: "lunch" }).price
      dinner_price = MenuMenuItem.joins(:menu).find_by(menu_item: burger, menus: { name: "dinner" }).price

      expect(lunch_price).to eq(9.0)
      expect(dinner_price).to eq(15.0)
    end

    it "handles the dishes key variant" do
      data = {
        "restaurants" => [
          {
            "name" => "Casa del Poppo",
            "menus" => [
              {
                "name" => "lunch",
                "dishes" => [
                  { "name" => "Chicken Wings", "price" => 9.0 }
                ]
              }
            ]
          }
        ]
      }

      described_class.new(data).call

      expect(MenuItem.find_by(name: "Chicken Wings")).to be_present
    end

    it "deduplicates items within the same menu" do
      data = {
        "restaurants" => [
          {
            "name" => "Test Place",
            "menus" => [
              {
                "name" => "lunch",
                "dishes" => [
                  { "name" => "Chicken Wings", "price" => 9.0 },
                  { "name" => "Chicken Wings", "price" => 9.0 }
                ]
              }
            ]
          }
        ]
      }

      described_class.new(data).call

      expect(MenuMenuItem.count).to eq(1)
    end

    it "handles special characters in names" do
      data = {
        "restaurants" => [
          {
            "name" => "Fancy Place",
            "menus" => [
              {
                "name" => "dinner",
                "dishes" => [
                  { "name" => 'Mega "Burger"', "price" => 22.0 },
                  { "name" => "Lobster Mac & Cheese", "price" => 31.0 }
                ]
              }
            ]
          }
        ]
      }

      described_class.new(data).call

      expect(MenuItem.find_by(name: 'Mega "Burger"')).to be_present
      expect(MenuItem.find_by(name: "Lobster Mac & Cheese")).to be_present
    end

    it "imports multiple restaurants correctly" do
      data = {
        "restaurants" => [
          {
            "name" => "Poppo's Cafe",
            "menus" => [
              { "name" => "lunch", "menu_items" => [{ "name" => "Burger", "price" => 9.0 }] }
            ]
          },
          {
            "name" => "Casa del Poppo",
            "menus" => [
              { "name" => "dinner", "dishes" => [{ "name" => "Steak", "price" => 25.0 }] }
            ]
          }
        ]
      }
      logs = described_class.new(data).call

      expect(Restaurant.count).to eq(2)
      expect(logs.all? { |l| l[:status] == "success" }).to be true
    end

    it "raises for missing restaurants key" do
      expect {
        described_class.new({}).call
      }.to raise_error(ArgumentError, "missing restaurants key")
    end

    it "is idempotent - running twice does not duplicate data" do
      2.times { described_class.new(valid_data).call }

      expect(Restaurant.count).to eq(1)
      expect(MenuItem.count).to eq(3)
    end

    it "returns failure logs when a restaurant import fails" do
      data = {
        "restaurants" => [
          { "name" => nil, "menus" => [] }
        ]
      }

      logs = described_class.new(data).call

      expect(logs.any? { |l| l[:status] == "failed" }).to be true
    end
  end
end
