require "rails_helper"

RSpec.describe MenuItem, type: :model do
  describe "associations" do
    it { should have_many(:menu_menu_items).dependent(:destroy) }
    it { should have_many(:menus).through(:menu_menu_items) }
  end

  describe "validations" do
    subject { create(:menu_item) }

    it { should validate_presence_of(:name) }
    it { should validate_uniqueness_of(:name) }
  end

  describe "uniqueness" do
    it "does not allow duplicate names" do
      create(:menu_item, name: "Burger")
      duplicate = build(:menu_item, name: "Burger")
      expect(duplicate).not_to be_valid
    end
  end
end
