module AuthHelpers
  def json_headers
    {
      "Accept" => "application/json",
      "Content-Type" => "application/json"
    }
  end

  def auth_headers_for(user)
    post user_session_path,
         params: { user: { email: user.email, password: user.password } },
         headers: json_headers,
         as: :json
    expect(response).to be_successful, -> { "login failed: #{response.status} #{response.body}" }
    auth = response.headers["Authorization"]
    raise "Missing JWT in Authorization header" unless auth
    token = auth.delete_prefix("Bearer ").strip
    json_headers.merge("Authorization" => "Bearer #{token}")
  end
end

RSpec.configure do |config|
  config.include AuthHelpers, type: :request
end
