require "rails_helper"

RSpec.describe MenuMenuItem, type: :model do
  describe "associations" do
    it { should belong_to(:menu) }
    it { should belong_to(:menu_item) }
  end

  describe "validations" do
    it { should validate_presence_of(:price) }
    it { should validate_numericality_of(:price).is_greater_than_or_equal_to(0) }

    it "does not allow the same item on the same menu twice" do
      menu = create(:menu)
      item = create(:menu_item)
      create(:menu_menu_item, menu: menu, menu_item: item, price: 10.0)

      duplicate = build(:menu_menu_item, menu: menu, menu_item: item, price: 12.0)
      expect(duplicate).not_to be_valid
    end
  end

  describe "same item on different menus" do
    it "allows the same item on different menus with different prices" do
      restaurant = create(:restaurant)
      lunch = create(:menu, name: "lunch", restaurant: restaurant)
      dinner = create(:menu, name: "dinner", restaurant: restaurant)
      burger = create(:menu_item, name: "Burger")

      mmi1 = create(:menu_menu_item, menu: lunch, menu_item: burger, price: 9.0)
      mmi2 = create(:menu_menu_item, menu: dinner, menu_item: burger, price: 15.0)

      expect(mmi1).to be_valid
      expect(mmi2).to be_valid
      expect(mmi1.price).to eq(9.0)
      expect(mmi2.price).to eq(15.0)
    end
  end
end
