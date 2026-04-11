require "rails_helper"

RSpec.describe "ApplicationController behavior", type: :request do
  describe "CORS handling" do
    it "responds to API preflight requests and echoes requested headers" do
      allow(ENV).to receive(:fetch).and_call_original
      allow(ENV).to receive(:fetch).with("API_ALLOW_ORIGIN", "*").and_return("http://localhost:3000")

      options "/api/v1/employees", headers: {
        "Access-Control-Request-Headers" => "Content-Type, X-Trace-Id"
      }

      expect(response).to have_http_status(:no_content)
      expect(response.headers["Access-Control-Allow-Origin"]).to eq("http://localhost:3000")
      expect(response.headers["Access-Control-Allow-Headers"]).to eq("Content-Type, X-Trace-Id")
      expect(response.headers["Access-Control-Allow-Methods"]).to include("PATCH")
      expect(response.headers["Vary"]).to include("Origin")
    end

    it "uses default allowed headers when the request does not provide any" do
      options "/api/v1/employees"

      expect(response).to have_http_status(:no_content)
      expect(response.headers["Access-Control-Allow-Headers"]).to eq("Content-Type, Accept, Origin")
    end
  end

  describe "shared error handling" do
    it "returns invalid_request when required params are missing" do
      get "/api/v1/salary_insights", headers: json_headers

      expect(response).to have_http_status(:unprocessable_content)
      expect(json_response).to include(
        "error" => "invalid_request"
      )
      expect(json_response.fetch("message")).to include("param is missing or the value is empty or invalid: country_code")
    end
  end
end