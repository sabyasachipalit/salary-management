class ApplicationController < ActionController::API
	after_action :apply_cors_headers

	rescue_from ActionController::ParameterMissing, with: :render_parameter_missing
	rescue_from ActiveRecord::RecordNotFound, with: :render_record_not_found

	def preflight
		head :no_content
	end

	private

	def apply_cors_headers
		headers["Access-Control-Allow-Origin"] = ENV.fetch("API_ALLOW_ORIGIN", "*")
		headers["Access-Control-Allow-Methods"] = "GET, POST, PUT, PATCH, DELETE, OPTIONS, HEAD"
		headers["Access-Control-Allow-Headers"] =
			request.headers["HTTP_ACCESS_CONTROL_REQUEST_HEADERS"] ||
			request.headers["Access-Control-Request-Headers"].presence ||
			"Content-Type, Accept, Origin"
		headers["Vary"] = [headers["Vary"], "Origin"].compact.join(", ")
	end

	def render_parameter_missing(error)
		render json: { error: "invalid_request", message: error.message }, status: :unprocessable_entity
	end

	def render_record_not_found
		render json: { error: "not_found", message: "The requested resource could not be found." }, status: :not_found
	end
end
