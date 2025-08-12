# frozen_string_literal: true

require "webmock_helper"

RSpec.describe Langsmith::Client, "#events" do
  let(:api_key) { "fake-api-key" }
  let(:client) { Langsmith::Client.new(api_key: api_key) }
  let(:event_id) { "event_123456" }
  let(:event_name) { "test_event" }
  let(:event_data) { { "value" => 42 } }
  let(:event_metadata) { { "source" => "test" } }
  let(:event_response) do
    {
      "id" => event_id,
      "name" => event_name,
      "data" => event_data,
      "metadata" => event_metadata,
      "created_at" => "2023-01-01T00:00:00Z"
    }
  end
  let(:events_list) { [event_response] }

  describe "#create_event" do
    before do
      stub_request(:post, "#{Langsmith::DEFAULT_API_URL}/events")
        .with(
          body: {
            name: event_name,
            data: event_data,
            metadata: event_metadata
          }.to_json,
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json",
            "Accept" => "*/*",
            "Accept-Encoding" => "gzip;q=1.0,deflate;q=0.6,identity;q=0.3",
            "User-Agent" => "Faraday v2.13.4"
          }
        )
        .to_return(status: 200, body: event_response.to_json)
    end

    it "creates an event" do
      result = client.create_event(
        name: event_name,
        data: event_data,
        metadata: event_metadata
      )
      
      expect(result).to eq(event_response)
      expect(result["id"]).to eq(event_id)
      expect(result["name"]).to eq(event_name)
      expect(result["data"]).to eq(event_data)
      expect(result["metadata"]).to eq(event_metadata)
    end

    it "creates an event without metadata" do
      stub_request(:post, "#{Langsmith::DEFAULT_API_URL}/events")
        .with(
          body: {
            name: event_name,
            data: event_data
          }.to_json,
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json",
            "Accept" => "*/*",
            "Accept-Encoding" => "gzip;q=1.0,deflate;q=0.6,identity;q=0.3",
            "User-Agent" => "Faraday v2.13.4"
          }
        )
        .to_return(status: 200, body: event_response.to_json)

      result = client.create_event(
        name: event_name,
        data: event_data
      )
      
      expect(result).to eq(event_response)
    end
  end

  describe "#list_events" do
    before do
      stub_request(:get, "#{Langsmith::DEFAULT_API_URL}/events")
        .with(
          query: {
            limit: 100,
            offset: 0
          },
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json",
            "Accept" => "*/*",
            "Accept-Encoding" => "gzip;q=1.0,deflate;q=0.6,identity;q=0.3",
            "User-Agent" => "Faraday v2.13.4"
          }
        )
        .to_return(status: 200, body: events_list.to_json)
    end

    it "lists events with default parameters" do
      result = client.list_events
      
      expect(result).to eq(events_list)
      expect(result.first["id"]).to eq(event_id)
      expect(result.first["name"]).to eq(event_name)
    end

    it "lists events with custom parameters" do
      start_time = Time.new(2023, 1, 1)
      end_time = Time.new(2023, 1, 31)
      
      stub_request(:get, "#{Langsmith::DEFAULT_API_URL}/events")
        .with(
          query: {
            name: event_name,
            start_time: start_time.iso8601,
            end_time: end_time.iso8601,
            limit: 50,
            offset: 10
          },
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json",
            "Accept" => "*/*",
            "Accept-Encoding" => "gzip;q=1.0,deflate;q=0.6,identity;q=0.3",
            "User-Agent" => "Faraday v2.13.4"
          }
        )
        .to_return(status: 200, body: events_list.to_json)

      result = client.list_events(
        name: event_name,
        start_time: start_time,
        end_time: end_time,
        limit: 50,
        offset: 10
      )
      
      expect(result).to eq(events_list)
    end
  end
end
