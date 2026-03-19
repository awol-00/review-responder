class GoogleBusinessClient
  class ApiError < StandardError
    attr_reader :status, :body

    def initialize(message, status: nil, body: nil)
      @status = status
      @body = body
      super(message)
    end
  end

  # Google split the Business Profile API into separate services:
  # https://developers.google.com/my-business/ref_overview
  ACCOUNTS_URL = "https://mybusinessaccountmanagement.googleapis.com/v1"
  LOCATIONS_URL = "https://mybusinessbusinessinformation.googleapis.com/v1"
  REVIEWS_URL = "https://mybusiness.googleapis.com/v4"
  TOKEN_URL = "https://oauth2.googleapis.com/token"

  STAR_RATINGS = { "ONE" => 1, "TWO" => 2, "THREE" => 3, "FOUR" => 4, "FIVE" => 5 }.freeze

  attr_reader :access_token

  def initialize(access_token:)
    @access_token = access_token
  end

  def self.exchange_code(code:)
    post_form(TOKEN_URL, {
      code: code,
      client_id: ENV.fetch("GOOGLE_CLIENT_ID"),
      client_secret: ENV.fetch("GOOGLE_CLIENT_SECRET"),
      redirect_uri: ENV.fetch("GOOGLE_REDIRECT_URI"),
      grant_type: "authorization_code"
    })
  end

  def self.refresh_token(refresh_token:)
    post_form(TOKEN_URL, {
      client_id: ENV.fetch("GOOGLE_CLIENT_ID"),
      client_secret: ENV.fetch("GOOGLE_CLIENT_SECRET"),
      refresh_token: refresh_token,
      grant_type: "refresh_token"
    })
  end

  def self.star_rating_to_number(rating)
    STAR_RATINGS[rating] || 0
  end

  def list_accounts
    data = get("#{ACCOUNTS_URL}/accounts")
    data["accounts"] || []
  end

  def list_locations(account_name)
    # v1 Business Information API uses readMask to select fields
    data = get("#{LOCATIONS_URL}/#{account_name}/locations", readMask: "name")
    data["locations"] || []
  end

  def fetch_reviews(location_id)
    # Reviews still use the v4 API
    data = get("#{REVIEWS_URL}/#{location_id}/reviews", pageSize: 50, orderBy: "updateTime desc")
    data["reviews"] || []
  end

  def post_reply(review_resource_name, comment)
    put_json("#{REVIEWS_URL}/#{review_resource_name}/reply", { comment: comment })
  end

  private

  def get(url, params = {})
    uri = URI(url)
    uri.query = URI.encode_www_form(params) if params.any?

    request = Net::HTTP::Get.new(uri)
    request["Authorization"] = "Bearer #{access_token}"

    perform(uri, request)
  end

  def put_json(url, body)
    uri = URI(url)
    request = Net::HTTP::Put.new(uri)
    request["Authorization"] = "Bearer #{access_token}"
    request["Content-Type"] = "application/json"
    request.body = body.to_json

    perform(uri, request)
  end

  def self.post_form(url, params)
    uri = URI(url)
    request = Net::HTTP::Post.new(uri)
    request["Content-Type"] = "application/json"
    request.body = params.to_json

    response = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true) do |http|
      http.request(request)
    end

    parse_response(response)
  end

  def perform(uri, request)
    response = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true) do |http|
      http.request(request)
    end

    self.class.parse_response(response)
  end

  def self.parse_response(response)
    content_type = response["content-type"] || ""

    unless content_type.include?("application/json")
      Rails.logger.error("[GoogleBusinessClient] Non-JSON response: status=#{response.code} content_type=#{content_type} body=#{response.body.first(500)}")
      raise ApiError.new(
        "Google API returned non-JSON response (#{response.code})",
        status: response.code.to_i,
        body: { raw: response.body.first(500) }
      )
    end

    parsed = JSON.parse(response.body)

    unless response.is_a?(Net::HTTPSuccess)
      message = parsed["error_description"] || parsed.dig("error", "message") || "Google API error"
      Rails.logger.error("[GoogleBusinessClient] API error: status=#{response.code} message=#{message}")
      raise ApiError.new(message, status: response.code.to_i, body: parsed)
    end

    parsed
  end
end
