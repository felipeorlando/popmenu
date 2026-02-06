module Api
  module V1
    class MenuItemsController < BaseController
      before_action :set_restaurant
      before_action :set_menu

      def create
        @menu_item = MenuItem.find_or_initialize_by(name: menu_item_params[:name])

        if @menu_item.new_record? && !@menu_item.save
          return render json: { errors: @menu_item.errors.full_messages }, status: :unprocessable_entity
        end

        @menu_menu_item = @menu.menu_menu_items.build(
          menu_item: @menu_item,
          price: menu_item_params[:price]
        )

        if @menu_menu_item.save
          render :show, status: :created
        else
          render json: { errors: @menu_menu_item.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def destroy
        menu_menu_item = @menu.menu_menu_items.find_by!(menu_item_id: params[:id])
        menu_menu_item.destroy
        head :no_content
      end

      private

      def set_restaurant
        @restaurant = Restaurant.find(params[:restaurant_id])
      end

      def set_menu
        @menu = @restaurant.menus.find(params[:menu_id])
      end

      def menu_item_params
        params.require(:menu_item).permit(:name, :price)
      end
    end
  end
end
