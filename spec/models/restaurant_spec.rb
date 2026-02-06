require "rails_helper"

RSpec.describe Restaurant, type: :model do
  describe "associations" do
    it { should have_many(:menus).dependent(:destroy) }
    it { should have_many(:menu_items).through(:menus) }
  end

  describe "validations" do
    subject { create(:restaurant) }

    it { should validate_presence_of(:name) }
    it { should validate_uniqueness_of(:name) }
  end
end
