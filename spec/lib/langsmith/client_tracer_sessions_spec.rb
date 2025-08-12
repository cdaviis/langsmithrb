# frozen_string_literal: true

require "webmock_helper"

RSpec.describe Langsmith::Client, "#tracer_sessions" do
  let(:api_key) { "fake-api-key" }
  let(:client) { Langsmith::Client.new(api_key: api_key) }
  let(:tracer_session_id) { "ts_123456" }
  let(:tracer_session_name) { "Test Tracer Session" }
  let(:tracer_session_metadata) { { "source" => "test" } }
  let(:tracer_session_data) do
    {
      "id" => tracer_session_id,
      "name" => tracer_session_name,
      "metadata" => tracer_session_metadata,
      "created_at" => "2023-01-01T00:00:00Z"
    }
  end
  let(:tracer_sessions_list) { [tracer_session_data] }

  describe "#create_tracer_session" do
    before do
      stub_request(:post, "#{Langsmith::DEFAULT_API_URL}/tracer-sessions")
        .with(
          body: {
            name: tracer_session_name,
            metadata: tracer_session_metadata
          }.to_json,
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json"
          }
        )
        .to_return(status: 200, body: tracer_session_data.to_json)
    end

    it "creates a tracer session" do
      result = client.create_tracer_session(
        name: tracer_session_name,
        metadata: tracer_session_metadata
      )
      
      expect(result).to eq(tracer_session_data)
      expect(result["id"]).to eq(tracer_session_id)
      expect(result["name"]).to eq(tracer_session_name)
      expect(result["metadata"]).to eq(tracer_session_metadata)
    end
  end

  describe "#get_tracer_session" do
    before do
      stub_request(:get, "#{Langsmith::DEFAULT_API_URL}/tracer-sessions/#{tracer_session_id}")
        .with(
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json"
          }
        )
        .to_return(status: 200, body: tracer_session_data.to_json)
    end

    it "gets a tracer session by ID" do
      result = client.get_tracer_session(id: tracer_session_id)
      
      expect(result).to eq(tracer_session_data)
      expect(result["id"]).to eq(tracer_session_id)
      expect(result["name"]).to eq(tracer_session_name)
    end
  end

  describe "#list_tracer_sessions" do
    before do
      stub_request(:get, "#{Langsmith::DEFAULT_API_URL}/tracer-sessions")
        .with(
          query: {
            limit: 100,
            offset: 0
          },
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json"
          }
        )
        .to_return(status: 200, body: tracer_sessions_list.to_json)
    end

    it "lists tracer sessions with default parameters" do
      result = client.list_tracer_sessions
      
      expect(result).to eq(tracer_sessions_list)
      expect(result.first["id"]).to eq(tracer_session_id)
    end

    it "lists tracer sessions with custom parameters" do
      stub_request(:get, "#{Langsmith::DEFAULT_API_URL}/tracer-sessions")
        .with(
          query: {
            limit: 50,
            offset: 10
          },
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json"
          }
        )
        .to_return(status: 200, body: tracer_sessions_list.to_json)

      result = client.list_tracer_sessions(limit: 50, offset: 10)
      
      expect(result).to eq(tracer_sessions_list)
    end
  end
end
