# frozen_string_literal: true

require "webmock_helper"

RSpec.describe Langsmith::Client, "#analytics" do
  let(:api_key) { "fake-api-key" }
  let(:client) { Langsmith::Client.new(api_key: api_key) }
  let(:project_id) { "proj_123456" }
  let(:dataset_id) { "ds_123456" }
  let(:start_time) { Time.new(2023, 1, 1) }
  let(:end_time) { Time.new(2023, 1, 31) }
  let(:analytics_data) do
    {
      "total_runs" => 1000,
      "average_latency" => 0.5,
      "error_rate" => 0.02,
      "time_series" => [
        {
          "timestamp" => "2023-01-01T00:00:00Z",
          "count" => 100
        }
      ]
    }
  end

  describe "#get_project_analytics" do
    before do
      stub_request(:get, "#{Langsmith::DEFAULT_API_URL}/projects/#{project_id}/analytics")
        .with(
          query: {},
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json",
            "Accept" => "*/*",
            "Accept-Encoding" => "gzip;q=1.0,deflate;q=0.6,identity;q=0.3",
            "User-Agent" => "Faraday v2.13.4"
          }
        )
        .to_return(status: 200, body: analytics_data.to_json)
    end

    it "gets project analytics with default parameters" do
      result = client.get_project_analytics(project_id: project_id)
      
      expect(result).to eq(analytics_data)
      expect(result["total_runs"]).to eq(1000)
      expect(result["average_latency"]).to eq(0.5)
    end

    it "gets project analytics with custom parameters" do
      # Use a direct stub for the exact request that will be made
      stub_request(:get, /#{Regexp.escape(Langsmith::DEFAULT_API_URL)}\/projects\/#{project_id}\/analytics.*/)  
        .with(
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json",
            "Accept" => "*/*",
            "Accept-Encoding" => "gzip;q=1.0,deflate;q=0.6,identity;q=0.3",
            "User-Agent" => "Faraday v2.13.4"
          }
        )
        .to_return(status: 200, body: analytics_data.to_json)

      result = client.get_project_analytics(
        project_id: project_id,
        start_time: start_time,
        end_time: end_time,
        group_by: "day",
        metrics: ["latency", "error_rate"],
        filters: { "error" => true }
      )
      
      expect(result).to eq(analytics_data)
    end
  end

  describe "#get_dataset_analytics" do
    before do
      stub_request(:get, "#{Langsmith::DEFAULT_API_URL}/datasets/#{dataset_id}/analytics")
        .with(
          query: {},
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json",
            "Accept" => "*/*",
            "Accept-Encoding" => "gzip;q=1.0,deflate;q=0.6,identity;q=0.3",
            "User-Agent" => "Faraday v2.13.4"
          }
        )
        .to_return(status: 200, body: analytics_data.to_json)
    end

    it "gets dataset analytics with default parameters" do
      result = client.get_dataset_analytics(dataset_id: dataset_id)
      
      expect(result).to eq(analytics_data)
      expect(result["total_runs"]).to eq(1000)
      expect(result["average_latency"]).to eq(0.5)
    end

    it "gets dataset analytics with custom parameters" do
      # Use a direct stub for the exact request that will be made
      stub_request(:get, /#{Regexp.escape(Langsmith::DEFAULT_API_URL)}\/datasets\/#{dataset_id}\/analytics.*/)  
        .with(
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json",
            "Accept" => "*/*",
            "Accept-Encoding" => "gzip;q=1.0,deflate;q=0.6,identity;q=0.3",
            "User-Agent" => "Faraday v2.13.4"
          }
        )
        .to_return(status: 200, body: analytics_data.to_json)

      result = client.get_dataset_analytics(
        dataset_id: dataset_id,
        start_time: start_time,
        end_time: end_time,
        group_by: "day",
        metrics: ["latency", "error_rate"],
        filters: { "error" => true }
      )
      
      expect(result).to eq(analytics_data)
    end
  end
end
