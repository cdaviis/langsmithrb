# frozen_string_literal: true

require "webmock_helper"

RSpec.describe Langsmith::Client, "#annotation_queues" do
  let(:api_key) { "fake-api-key" }
  let(:client) { Langsmith::Client.new(api_key: api_key) }
  let(:queue_id) { "queue_123456" }
  let(:queue_name) { "Test Annotation Queue" }
  let(:queue_description) { "A test annotation queue" }
  let(:queue_metadata) { { "priority" => "high" } }
  let(:queue_data) do
    {
      "id" => queue_id,
      "name" => queue_name,
      "description" => queue_description,
      "metadata" => queue_metadata,
      "created_at" => "2023-01-01T00:00:00Z"
    }
  end
  let(:queues_list) { [queue_data] }

  describe "#create_annotation_queue" do
    before do
      stub_request(:post, "#{Langsmith::DEFAULT_API_URL}/annotation-queues")
        .with(
          body: {
            name: queue_name,
            metadata: queue_metadata,
            description: queue_description
          }.to_json,
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json",
            "Accept" => "*/*",
            "Accept-Encoding" => "gzip;q=1.0,deflate;q=0.6,identity;q=0.3",
            "User-Agent" => "Faraday v2.13.4"
          }
        )
        .to_return(status: 200, body: queue_data.to_json)
    end

    it "creates an annotation queue" do
      result = client.create_annotation_queue(
        name: queue_name,
        description: queue_description,
        metadata: queue_metadata
      )
      
      expect(result).to eq(queue_data)
      expect(result["id"]).to eq(queue_id)
      expect(result["name"]).to eq(queue_name)
      expect(result["description"]).to eq(queue_description)
      expect(result["metadata"]).to eq(queue_metadata)
    end
  end

  describe "#get_annotation_queue" do
    before do
      stub_request(:get, "#{Langsmith::DEFAULT_API_URL}/annotation-queues/#{queue_id}")
        .with(
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json"
          }
        )
        .to_return(status: 200, body: queue_data.to_json)
    end

    it "gets an annotation queue by ID" do
      result = client.get_annotation_queue(id: queue_id)
      
      expect(result).to eq(queue_data)
      expect(result["id"]).to eq(queue_id)
      expect(result["name"]).to eq(queue_name)
      expect(result["description"]).to eq(queue_description)
    end
  end

  describe "#list_annotation_queues" do
    before do
      stub_request(:get, "#{Langsmith::DEFAULT_API_URL}/annotation-queues")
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
        .to_return(status: 200, body: queues_list.to_json)
    end

    it "lists annotation queues with default parameters" do
      result = client.list_annotation_queues
      
      expect(result).to eq(queues_list)
      expect(result.first["id"]).to eq(queue_id)
      expect(result.first["name"]).to eq(queue_name)
    end

    it "lists annotation queues with custom parameters" do
      stub_request(:get, "#{Langsmith::DEFAULT_API_URL}/annotation-queues")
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
        .to_return(status: 200, body: queues_list.to_json)

      result = client.list_annotation_queues(limit: 50, offset: 10)
      
      expect(result).to eq(queues_list)
    end
  end

  describe "#update_annotation_queue" do
    let(:updated_name) { "Updated Queue Name" }
    let(:updated_description) { "Updated queue description" }
    let(:updated_metadata) { { "priority" => "low" } }
    let(:updated_queue_data) do
      queue_data.merge(
        "name" => updated_name,
        "description" => updated_description,
        "metadata" => updated_metadata
      )
    end

    before do
      stub_request(:patch, "#{Langsmith::DEFAULT_API_URL}/annotation-queues/#{queue_id}")
        .with(
          body: {
            name: updated_name,
            description: updated_description,
            metadata: updated_metadata
          }.to_json,
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json"
          }
        )
        .to_return(status: 200, body: updated_queue_data.to_json)
    end

    it "updates an annotation queue" do
      result = client.update_annotation_queue(
        id: queue_id,
        name: updated_name,
        description: updated_description,
        metadata: updated_metadata
      )
      
      expect(result).to eq(updated_queue_data)
      expect(result["id"]).to eq(queue_id)
      expect(result["name"]).to eq(updated_name)
      expect(result["description"]).to eq(updated_description)
      expect(result["metadata"]).to eq(updated_metadata)
    end

    it "updates an annotation queue with partial data" do
      stub_request(:patch, "#{Langsmith::DEFAULT_API_URL}/annotation-queues/#{queue_id}")
        .with(
          body: {
            name: updated_name
          }.to_json,
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json"
          }
        )
        .to_return(status: 200, body: updated_queue_data.to_json)

      result = client.update_annotation_queue(id: queue_id, name: updated_name)
      
      expect(result).to eq(updated_queue_data)
    end
  end

  describe "#delete_annotation_queue" do
    before do
      stub_request(:delete, "#{Langsmith::DEFAULT_API_URL}/annotation-queues/#{queue_id}")
        .with(
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json"
          }
        )
        .to_return(status: 200, body: "{}")
    end

    it "deletes an annotation queue" do
      result = client.delete_annotation_queue(id: queue_id)
      
      expect(result).to be true
    end
  end
end
