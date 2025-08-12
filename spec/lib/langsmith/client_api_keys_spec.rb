# frozen_string_literal: true

require "webmock_helper"

RSpec.describe Langsmith::Client, "#api_keys" do
  let(:api_key) { "fake-api-key" }
  let(:client) { Langsmith::Client.new(api_key: api_key) }
  let(:key_id) { "key_123456" }
  let(:key_name) { "Test API Key" }
  let(:key_data) do
    {
      "id" => key_id,
      "name" => key_name,
      "created_at" => "2023-01-01T00:00:00Z",
      "expires_at" => "2024-01-01T00:00:00Z"
    }
  end
  let(:keys_list) { [key_data] }

  describe "#list_api_keys" do
    before do
      stub_request(:get, "#{Langsmith::DEFAULT_API_URL}/api-key")
        .with(
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json"
          }
        )
        .to_return(status: 200, body: keys_list.to_json)
    end

    it "lists API keys" do
      result = client.list_api_keys
      
      expect(result).to eq(keys_list)
      expect(result.first["id"]).to eq(key_id)
      expect(result.first["name"]).to eq(key_name)
    end
  end

  describe "#create_api_key" do
    let(:new_key_data) do
      key_data.merge("key" => "new-api-key-value")
    end

    before do
      stub_request(:post, "#{Langsmith::DEFAULT_API_URL}/api-key")
        .with(
          body: {
            name: key_name
          }.to_json,
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json"
          }
        )
        .to_return(status: 200, body: new_key_data.to_json)
    end

    it "creates an API key" do
      result = client.create_api_key(name: key_name)
      
      expect(result).to eq(new_key_data)
      expect(result["id"]).to eq(key_id)
      expect(result["name"]).to eq(key_name)
      expect(result["key"]).to eq("new-api-key-value")
    end

    it "creates an API key with expiration" do
      expires_at = Time.now + 86400 # 1 day from now
      
      stub_request(:post, "#{Langsmith::DEFAULT_API_URL}/api-key")
        .with(
          body: {
            name: key_name,
            expires_at: expires_at.iso8601
          }.to_json,
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json"
          }
        )
        .to_return(status: 200, body: new_key_data.to_json)

      result = client.create_api_key(name: key_name, expires_at: expires_at)
      
      expect(result).to eq(new_key_data)
    end
  end

  describe "#delete_api_key" do
    before do
      stub_request(:delete, "#{Langsmith::DEFAULT_API_URL}/api-key/#{key_id}")
        .with(
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json"
          }
        )
        .to_return(status: 200, body: "{}")
    end

    it "deletes an API key" do
      result = client.delete_api_key(id: key_id)
      
      expect(result).to be true
    end
  end
end
