# frozen_string_literal: true

require "webmock_helper"

RSpec.describe Langsmith::Client, "#tags" do
  let(:api_key) { "fake-api-key" }
  let(:client) { Langsmith::Client.new(api_key: api_key) }
  let(:tag_id) { "tag_123456" }
  let(:tag_name) { "Test Tag" }
  let(:tag_data) do
    {
      "id" => tag_id,
      "name" => tag_name,
      "created_at" => "2023-01-01T00:00:00Z"
    }
  end
  let(:tags_list) { [tag_data] }

  describe "#create_tag" do
    before do
      stub_request(:post, "#{Langsmith::DEFAULT_API_URL}/tags")
        .with(
          body: {
            name: tag_name
          }.to_json,
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json"
          }
        )
        .to_return(status: 200, body: tag_data.to_json)
    end

    it "creates a tag" do
      result = client.create_tag(name: tag_name)
      
      expect(result).to eq(tag_data)
      expect(result["id"]).to eq(tag_id)
      expect(result["name"]).to eq(tag_name)
    end
  end

  describe "#get_tag" do
    before do
      stub_request(:get, "#{Langsmith::DEFAULT_API_URL}/tags/#{tag_id}")
        .with(
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json"
          }
        )
        .to_return(status: 200, body: tag_data.to_json)
    end

    it "gets a tag by ID" do
      result = client.get_tag(id: tag_id)
      
      expect(result).to eq(tag_data)
      expect(result["id"]).to eq(tag_id)
      expect(result["name"]).to eq(tag_name)
    end
  end

  describe "#list_tags" do
    before do
      stub_request(:get, "#{Langsmith::DEFAULT_API_URL}/tags")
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
        .to_return(status: 200, body: tags_list.to_json)
    end

    it "lists tags with default parameters" do
      result = client.list_tags
      
      expect(result).to eq(tags_list)
      expect(result.first["id"]).to eq(tag_id)
      expect(result.first["name"]).to eq(tag_name)
    end

    it "lists tags with custom parameters" do
      stub_request(:get, "#{Langsmith::DEFAULT_API_URL}/tags")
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
        .to_return(status: 200, body: tags_list.to_json)

      result = client.list_tags(limit: 50, offset: 10)
      
      expect(result).to eq(tags_list)
    end
  end

  describe "#delete_tag" do
    before do
      stub_request(:delete, "#{Langsmith::DEFAULT_API_URL}/tags/#{tag_id}")
        .with(
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json"
          }
        )
        .to_return(status: 200, body: "{}")
    end

    it "deletes a tag" do
      result = client.delete_tag(id: tag_id)
      
      expect(result).to be true
    end
  end
end
