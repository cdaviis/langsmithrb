# frozen_string_literal: true

require "spec_helper"
require "webmock_helper"

RSpec.describe Langsmith::Client do
  let(:api_key) { "test-api-key" }
  let(:api_url) { "https://api.smith.langchain.com" }
  let(:client) { described_class.new(api_key: api_key, api_url: api_url) }

  describe "#create_webhook" do
    let(:url) { "https://example.com/webhook" }
    let(:event_types) { ["run.created", "run.updated"] }
    let(:metadata) { { "description" => "Test webhook" } }
    let(:expected_body) do
      {
        url: url,
        event_types: event_types,
        metadata: metadata
      }
    end
    let(:response_body) do
      {
        "id" => "webhook-id-1",
        "url" => url,
        "event_types" => event_types,
        "metadata" => metadata,
        "active" => true,
        "created_at" => "2023-01-01T00:00:00Z"
      }
    end

    before do
      stub_request(:post, "#{api_url}/webhooks")
        .with(
          body: expected_body.to_json,
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json"
          }
        )
        .to_return(
          status: 200,
          body: response_body.to_json,
          headers: { "Content-Type" => "application/json" }
        )
    end

    it "sends the correct request and returns the response" do
      result = client.create_webhook(url: url, event_types: event_types, metadata: metadata)
      expect(result).to eq(response_body)
    end

    context "without metadata" do
      let(:expected_body) do
        {
          url: url,
          event_types: event_types
        }
      end
      let(:response_body) do
        {
          "id" => "webhook-id-1",
          "url" => url,
          "event_types" => event_types,
          "active" => true,
          "created_at" => "2023-01-01T00:00:00Z"
        }
      end

      before do
        stub_request(:post, "#{api_url}/webhooks")
          .with(
            body: expected_body.to_json,
            headers: {
              "Authorization" => "Bearer #{api_key}",
              "Content-Type" => "application/json"
            }
          )
          .to_return(
            status: 200,
            body: response_body.to_json,
            headers: { "Content-Type" => "application/json" }
          )
      end

      it "sends the correct request without metadata" do
        result = client.create_webhook(url: url, event_types: event_types)
        expect(result).to eq(response_body)
      end
    end
  end

  describe "#get_webhook" do
    let(:webhook_id) { "webhook-id-1" }
    let(:response_body) do
      {
        "id" => webhook_id,
        "url" => "https://example.com/webhook",
        "event_types" => ["run.created", "run.updated"],
        "active" => true,
        "created_at" => "2023-01-01T00:00:00Z"
      }
    end

    before do
      stub_request(:get, "#{api_url}/webhooks/#{webhook_id}")
        .with(
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json"
          }
        )
        .to_return(
          status: 200,
          body: response_body.to_json,
          headers: { "Content-Type" => "application/json" }
        )
    end

    it "sends the correct request and returns the response" do
      result = client.get_webhook(id: webhook_id)
      expect(result).to eq(response_body)
    end
  end

  describe "#list_webhooks" do
    let(:limit) { 50 }
    let(:offset) { 10 }
    let(:response_body) do
      [
        {
          "id" => "webhook-id-1",
          "url" => "https://example.com/webhook1",
          "event_types" => ["run.created"],
          "active" => true,
          "created_at" => "2023-01-01T00:00:00Z"
        },
        {
          "id" => "webhook-id-2",
          "url" => "https://example.com/webhook2",
          "event_types" => ["run.updated"],
          "active" => true,
          "created_at" => "2023-01-02T00:00:00Z"
        }
      ]
    end

    before do
      stub_request(:get, "#{api_url}/webhooks")
        .with(
          query: { limit: limit, offset: offset },
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json"
          }
        )
        .to_return(
          status: 200,
          body: response_body.to_json,
          headers: { "Content-Type" => "application/json" }
        )
    end

    it "sends the correct request with parameters and returns the response" do
      result = client.list_webhooks(limit: limit, offset: offset)
      expect(result).to eq(response_body)
    end
  end

  describe "#update_webhook" do
    let(:webhook_id) { "webhook-id-1" }
    let(:url) { "https://example.com/updated-webhook" }
    let(:event_types) { ["run.created", "run.completed"] }
    let(:metadata) { { "description" => "Updated webhook" } }
    let(:active) { false }
    let(:expected_body) do
      {
        url: url,
        event_types: event_types,
        metadata: metadata,
        active: active
      }
    end
    let(:response_body) do
      {
        "id" => webhook_id,
        "url" => url,
        "event_types" => event_types,
        "metadata" => metadata,
        "active" => active,
        "updated_at" => "2023-01-03T00:00:00Z"
      }
    end

    before do
      stub_request(:patch, "#{api_url}/webhooks/#{webhook_id}")
        .with(
          body: expected_body.to_json,
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json"
          }
        )
        .to_return(
          status: 200,
          body: response_body.to_json,
          headers: { "Content-Type" => "application/json" }
        )
    end

    it "sends the correct request and returns the response" do
      result = client.update_webhook(
        id: webhook_id,
        url: url,
        event_types: event_types,
        metadata: metadata,
        active: active
      )
      expect(result).to eq(response_body)
    end

    context "with partial updates" do
      let(:expected_body) do
        {
          url: url
        }
      end
      let(:response_body) do
        {
          "id" => webhook_id,
          "url" => url,
          "event_types" => ["run.created"],
          "active" => true,
          "updated_at" => "2023-01-03T00:00:00Z"
        }
      end

      before do
        stub_request(:patch, "#{api_url}/webhooks/#{webhook_id}")
          .with(
            body: expected_body.to_json,
            headers: {
              "Authorization" => "Bearer #{api_key}",
              "Content-Type" => "application/json"
            }
          )
          .to_return(
            status: 200,
            body: response_body.to_json,
            headers: { "Content-Type" => "application/json" }
          )
      end

      it "sends only the specified fields for update" do
        result = client.update_webhook(id: webhook_id, url: url)
        expect(result).to eq(response_body)
      end
    end
  end

  describe "#delete_webhook" do
    let(:webhook_id) { "webhook-id-1" }
    let(:response_body) do
      {
        "success" => true
      }
    end

    before do
      stub_request(:delete, "#{api_url}/webhooks/#{webhook_id}")
        .with(
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json"
          }
        )
        .to_return(
          status: 200,
          body: response_body.to_json,
          headers: { "Content-Type" => "application/json" }
        )
    end

    it "sends the correct request and returns true" do
      result = client.delete_webhook(id: webhook_id)
      expect(result).to eq(true)
    end
  end
end
