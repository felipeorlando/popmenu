module Api
  module V1
    class MenusController < BaseController
      before_action :set_restaurant
      before_action :set_menu, only: %i[show update destroy]

      def index
        @menus = @restaurant.menus.includes(menu_menu_items: :menu_item)
      end

      def show
      end

      def create
        @menu = @restaurant.menus.build(menu_params)

        if @menu.save
          render :show, status: :created
        else
          render json: { errors: @menu.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def update
        if @menu.update(menu_params)
          render :show
        else
          render json: { errors: @menu.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def destroy
        @menu.destroy
        head :no_content
      end

      private

      def set_restaurant
        @restaurant = Restaurant.find(params[:restaurant_id])
      end

      def set_menu
        @menu = @restaurant.menus.includes(menu_menu_items: :menu_item).find(params[:id])
      end

      def menu_params
        params.require(:menu).permit(:name)
      end
    end
  end
end
