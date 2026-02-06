module Api
  module V1
    class RestaurantsController < BaseController
      before_action :set_restaurant, only: %i[show update destroy]

      def index
        @restaurants = Restaurant.includes(menus: { menu_menu_items: :menu_item }).all
      end

      def show
      end

      def create
        @restaurant = Restaurant.new(restaurant_params)

        if @restaurant.save
          render :show, status: :created
        else
          render json: { errors: @restaurant.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def update
        if @restaurant.update(restaurant_params)
          render :show
        else
          render json: { errors: @restaurant.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def destroy
        @restaurant.destroy
        head :no_content
      end

      private

      def set_restaurant
        @restaurant = Restaurant.includes(menus: { menu_menu_items: :menu_item }).find(params[:id])
      end

      def restaurant_params
        params.require(:restaurant).permit(:name)
      end
    end
  end
end
