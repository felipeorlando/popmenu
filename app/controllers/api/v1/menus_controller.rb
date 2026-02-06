module Api
  module V1
    class MenusController < BaseController
      before_action :set_menu, only: %i[show update destroy]

      def index
        @menus = Menu.includes(:menu_items).all
      end

      def show
      end

      def create
        @menu = Menu.new(menu_params)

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

      def set_menu
        @menu = Menu.includes(:menu_items).find(params[:id])
      end

      def menu_params
        params.require(:menu).permit(:name)
      end
    end
  end
end
