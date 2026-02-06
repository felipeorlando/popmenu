module Api
  module V1
    class ImportsController < BaseController
      def create
        json_data = if params[:file].present?
          JSON.parse(params[:file].read)
        elsif request.content_type&.include?("application/json")
          JSON.parse(request.raw_post)
        else
          return render json: { error: "request body or file parameter is required" }, status: :bad_request
        end

        service = RestaurantImportService.new(json_data)
        logs = service.call

        render json: { logs: logs }, status: :ok
      rescue JSON::ParserError => e
        render json: { error: "invalid json: #{e.message}" }, status: :unprocessable_entity
      rescue ArgumentError => e
        render json: { error: e.message }, status: :unprocessable_entity
      end
    end
  end
end
