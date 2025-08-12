# frozen_string_literal: true

require "webmock_helper"

RSpec.describe Langsmith::Client, "#feedback_configs" do
  let(:api_key) { "fake-api-key" }
  let(:client) { Langsmith::Client.new(api_key: api_key) }
  let(:config_id) { "fc_123456" }
  let(:config_name) { "Test Feedback Config" }
  let(:config_type) { "numeric" }
  let(:config_metadata) { { "min" => 1, "max" => 10 } }
  let(:config_data) do
    {
      "id" => config_id,
      "name" => config_name,
      "type" => config_type,
      "metadata" => config_metadata,
      "created_at" => "2023-01-01T00:00:00Z"
    }
  end
  let(:configs_list) { [config_data] }

  describe "#create_feedback_config" do
    before do
      stub_request(:post, "#{Langsmith::DEFAULT_API_URL}/feedback-configs")
        .with(
          body: {
            name: config_name,
            type: config_type,
            metadata: config_metadata
          }.to_json,
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json"
          }
        )
        .to_return(status: 200, body: config_data.to_json)
    end

    it "creates a feedback config" do
      result = client.create_feedback_config(
        name: config_name,
        type: config_type,
        metadata: config_metadata
      )
      
      expect(result).to eq(config_data)
      expect(result["id"]).to eq(config_id)
      expect(result["name"]).to eq(config_name)
      expect(result["type"]).to eq(config_type)
      expect(result["metadata"]).to eq(config_metadata)
    end
  end

  describe "#get_feedback_config" do
    before do
      stub_request(:get, "#{Langsmith::DEFAULT_API_URL}/feedback-configs/#{config_id}")
        .with(
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json"
          }
        )
        .to_return(status: 200, body: config_data.to_json)
    end

    it "gets a feedback config by ID" do
      result = client.get_feedback_config(id: config_id)
      
      expect(result).to eq(config_data)
      expect(result["id"]).to eq(config_id)
      expect(result["name"]).to eq(config_name)
      expect(result["type"]).to eq(config_type)
    end
  end

  describe "#list_feedback_configs" do
    before do
      stub_request(:get, "#{Langsmith::DEFAULT_API_URL}/feedback-configs")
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
        .to_return(status: 200, body: configs_list.to_json)
    end

    it "lists feedback configs with default parameters" do
      result = client.list_feedback_configs
      
      expect(result).to eq(configs_list)
      expect(result.first["id"]).to eq(config_id)
      expect(result.first["name"]).to eq(config_name)
    end

    it "lists feedback configs with custom parameters" do
      stub_request(:get, "#{Langsmith::DEFAULT_API_URL}/feedback-configs")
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
        .to_return(status: 200, body: configs_list.to_json)

      result = client.list_feedback_configs(limit: 50, offset: 10)
      
      expect(result).to eq(configs_list)
    end
  end

  describe "#update_feedback_config" do
    let(:updated_name) { "Updated Config Name" }
    let(:updated_type) { "categorical" }
    let(:updated_metadata) { { "categories" => ["good", "bad", "neutral"] } }
    let(:updated_config_data) do
      config_data.merge(
        "name" => updated_name,
        "type" => updated_type,
        "metadata" => updated_metadata
      )
    end

    before do
      stub_request(:patch, "#{Langsmith::DEFAULT_API_URL}/feedback-configs/#{config_id}")
        .with(
          body: {
            name: updated_name,
            type: updated_type,
            metadata: updated_metadata
          }.to_json,
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json"
          }
        )
        .to_return(status: 200, body: updated_config_data.to_json)
    end

    it "updates a feedback config" do
      result = client.update_feedback_config(
        id: config_id,
        name: updated_name,
        type: updated_type,
        metadata: updated_metadata
      )
      
      expect(result).to eq(updated_config_data)
      expect(result["id"]).to eq(config_id)
      expect(result["name"]).to eq(updated_name)
      expect(result["type"]).to eq(updated_type)
      expect(result["metadata"]).to eq(updated_metadata)
    end

    it "updates a feedback config with partial data" do
      stub_request(:patch, "#{Langsmith::DEFAULT_API_URL}/feedback-configs/#{config_id}")
        .with(
          body: {
            name: updated_name
          }.to_json,
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json"
          }
        )
        .to_return(status: 200, body: updated_config_data.to_json)

      result = client.update_feedback_config(id: config_id, name: updated_name)
      
      expect(result).to eq(updated_config_data)
    end
  end

  describe "#delete_feedback_config" do
    before do
      stub_request(:delete, "#{Langsmith::DEFAULT_API_URL}/feedback-configs/#{config_id}")
        .with(
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json"
          }
        )
        .to_return(status: 200, body: "{}")
    end

    it "deletes a feedback config" do
      result = client.delete_feedback_config(id: config_id)
      
      expect(result).to be true
    end
  end
end
