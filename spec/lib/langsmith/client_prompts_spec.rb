# frozen_string_literal: true

require "webmock_helper"

RSpec.describe Langsmith::Client, "#prompts" do
  let(:api_key) { "fake-api-key" }
  let(:client) { Langsmith::Client.new(api_key: api_key) }
  let(:prompt_id) { "prompt_123456" }
  let(:prompt_name) { "Test Prompt" }
  let(:prompt_template) { "Hello, my name is {{name}}. I am a {{occupation}}." }
  let(:prompt_metadata) { { "tags" => ["greeting", "introduction"] } }
  let(:prompt_data) do
    {
      "id" => prompt_id,
      "name" => prompt_name,
      "prompt_template" => prompt_template,
      "metadata" => prompt_metadata,
      "created_at" => "2023-01-01T00:00:00Z"
    }
  end
  let(:prompts_list) { [prompt_data] }

  describe "#create_prompt" do
    before do
      stub_request(:post, "#{Langsmith::DEFAULT_API_URL}/prompts")
        .with(
          body: {
            name: prompt_name,
            prompt_template: prompt_template,
            metadata: prompt_metadata
          }.to_json,
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json"
          }
        )
        .to_return(status: 200, body: prompt_data.to_json)
    end

    it "creates a prompt" do
      result = client.create_prompt(
        name: prompt_name,
        prompt_template: prompt_template,
        metadata: prompt_metadata
      )
      
      expect(result).to eq(prompt_data)
      expect(result["id"]).to eq(prompt_id)
      expect(result["name"]).to eq(prompt_name)
      expect(result["prompt_template"]).to eq(prompt_template)
      expect(result["metadata"]).to eq(prompt_metadata)
    end
  end

  describe "#get_prompt" do
    before do
      stub_request(:get, "#{Langsmith::DEFAULT_API_URL}/prompts/#{prompt_id}")
        .with(
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json"
          }
        )
        .to_return(status: 200, body: prompt_data.to_json)
    end

    it "gets a prompt by ID" do
      result = client.get_prompt(id: prompt_id)
      
      expect(result).to eq(prompt_data)
      expect(result["id"]).to eq(prompt_id)
      expect(result["name"]).to eq(prompt_name)
      expect(result["prompt_template"]).to eq(prompt_template)
    end
  end

  describe "#list_prompts" do
    before do
      stub_request(:get, "#{Langsmith::DEFAULT_API_URL}/prompts")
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
        .to_return(status: 200, body: prompts_list.to_json)
    end

    it "lists prompts with default parameters" do
      result = client.list_prompts
      
      expect(result).to eq(prompts_list)
      expect(result.first["id"]).to eq(prompt_id)
      expect(result.first["name"]).to eq(prompt_name)
    end

    it "lists prompts with custom parameters" do
      stub_request(:get, "#{Langsmith::DEFAULT_API_URL}/prompts")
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
        .to_return(status: 200, body: prompts_list.to_json)

      result = client.list_prompts(limit: 50, offset: 10)
      
      expect(result).to eq(prompts_list)
    end
  end

  describe "#update_prompt" do
    let(:updated_name) { "Updated Prompt Name" }
    let(:updated_template) { "Updated template with {{variable}}" }
    let(:updated_metadata) { { "tags" => ["updated"] } }
    let(:updated_prompt_data) do
      prompt_data.merge(
        "name" => updated_name,
        "prompt_template" => updated_template,
        "metadata" => updated_metadata
      )
    end

    before do
      stub_request(:patch, "#{Langsmith::DEFAULT_API_URL}/prompts/#{prompt_id}")
        .with(
          body: {
            name: updated_name,
            prompt_template: updated_template,
            metadata: updated_metadata
          }.to_json,
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json"
          }
        )
        .to_return(status: 200, body: updated_prompt_data.to_json)
    end

    it "updates a prompt" do
      result = client.update_prompt(
        id: prompt_id,
        name: updated_name,
        prompt_template: updated_template,
        metadata: updated_metadata
      )
      
      expect(result).to eq(updated_prompt_data)
      expect(result["id"]).to eq(prompt_id)
      expect(result["name"]).to eq(updated_name)
      expect(result["prompt_template"]).to eq(updated_template)
      expect(result["metadata"]).to eq(updated_metadata)
    end

    it "updates a prompt with partial data" do
      stub_request(:patch, "#{Langsmith::DEFAULT_API_URL}/prompts/#{prompt_id}")
        .with(
          body: {
            name: updated_name
          }.to_json,
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json"
          }
        )
        .to_return(status: 200, body: updated_prompt_data.to_json)

      result = client.update_prompt(id: prompt_id, name: updated_name)
      
      expect(result).to eq(updated_prompt_data)
    end
  end

  describe "#delete_prompt" do
    before do
      stub_request(:delete, "#{Langsmith::DEFAULT_API_URL}/prompts/#{prompt_id}")
        .with(
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json"
          }
        )
        .to_return(status: 200, body: "{}")
    end

    it "deletes a prompt" do
      result = client.delete_prompt(id: prompt_id)
      
      expect(result).to be true
    end
  end
end
