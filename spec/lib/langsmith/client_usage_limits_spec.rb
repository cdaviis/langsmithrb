# frozen_string_literal: true

require "webmock_helper"

RSpec.describe Langsmith::Client, "#usage_limits" do
  let(:api_key) { "fake-api-key" }
  let(:client) { Langsmith::Client.new(api_key: api_key) }
  let(:usage_limits_data) do
    {
      "runs" => {
        "limit" => 10000,
        "used" => 5000,
        "remaining" => 5000
      },
      "datasets" => {
        "limit" => 100,
        "used" => 25,
        "remaining" => 75
      },
      "examples" => {
        "limit" => 10000,
        "used" => 2500,
        "remaining" => 7500
      }
    }
  end
  let(:api_info_data) do
    {
      "version" => "1.0.0",
      "status" => "healthy",
      "environment" => "production"
    }
  end

  describe "#get_usage_limits" do
    before do
      stub_request(:get, "#{Langsmith::DEFAULT_API_URL}/usage-limits")
        .with(
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json"
          }
        )
        .to_return(status: 200, body: usage_limits_data.to_json)
    end

    it "gets usage limits" do
      result = client.get_usage_limits
      
      expect(result).to eq(usage_limits_data)
      expect(result["runs"]).to include("limit", "used", "remaining")
      expect(result["datasets"]).to include("limit", "used", "remaining")
      expect(result["examples"]).to include("limit", "used", "remaining")
    end
  end

  describe "#get_api_info" do
    before do
      stub_request(:get, "#{Langsmith::DEFAULT_API_URL}/info")
        .with(
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json"
          }
        )
        .to_return(status: 200, body: api_info_data.to_json)
    end

    it "gets API info" do
      result = client.get_api_info
      
      expect(result).to eq(api_info_data)
      expect(result["version"]).to eq("1.0.0")
      expect(result["status"]).to eq("healthy")
      expect(result["environment"]).to eq("production")
    end
  end
end
