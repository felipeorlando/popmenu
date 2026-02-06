module Api
  module V1
    class MenuItemsController < BaseController
      before_action :set_menu, only: %i[index create]
      before_action :set_menu_item, only: %i[update destroy]

      def index
        @menu_items = @menu.menu_items
      end

      def create
        @menu_item = @menu.menu_items.build(menu_item_params)

        if @menu_item.save
          render :show, status: :created
        else
          render json: { errors: @menu_item.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def update
        if @menu_item.update(menu_item_params)
          render :show
        else
          render json: { errors: @menu_item.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def destroy
        @menu_item.destroy
        head :no_content
      end

      private

      def set_menu
        @menu = Menu.find(params[:menu_id])
      end

      def set_menu_item
        @menu_item = MenuItem.find(params[:id])
      end

      def menu_item_params
        params.require(:menu_item).permit(:name, :price)
      end
    end
  end
end
