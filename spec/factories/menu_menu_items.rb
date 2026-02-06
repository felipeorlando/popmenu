FactoryBot.define do
  factory :menu_menu_item do
    menu
    menu_item
    price { Faker::Commerce.price(range: 1.0..50.0) }
  end
end
