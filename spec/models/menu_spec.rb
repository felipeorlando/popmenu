require "rails_helper"

RSpec.describe Menu, type: :model do
  describe "associations" do
    it { should have_many(:menu_items).dependent(:destroy) }
  end

  describe "validations" do
    it { should validate_presence_of(:name) }
  end

  describe "destroying a menu" do
    it "destroys associated menu items" do
      menu = create(:menu)
      create_list(:menu_item, 3, menu: menu)

      expect { menu.destroy }.to change(MenuItem, :count).by(-3)
    end
  end
end
