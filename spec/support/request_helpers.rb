module RequestHelpers
  def json_response
    response.parsed_body
  end

  def json_headers
    {
      "ACCEPT" => "application/json",
      "CONTENT_TYPE" => "application/json"
    }
  end
end

RSpec.configure do |config|
  config.include RequestHelpers, type: :request
end