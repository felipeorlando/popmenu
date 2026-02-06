require "rails_helper"

RSpec.describe Menu, type: :model do
  describe "associations" do
    it { should belong_to(:restaurant) }
    it { should have_many(:menu_menu_items).dependent(:destroy) }
    it { should have_many(:menu_items).through(:menu_menu_items) }
  end

  describe "validations" do
    it { should validate_presence_of(:name) }
  end

  describe "destroying a menu" do
    it "destroys join records but not the menu items themselves" do
      menu = create(:menu)
      item = create(:menu_item)
      create(:menu_menu_item, menu: menu, menu_item: item, price: 10.0)

      expect { menu.destroy }.to change(MenuMenuItem, :count).by(-1)
        .and change(MenuItem, :count).by(0)
    end
  end
end
