# frozen_string_literal: true

require "webmock_helper"

RSpec.describe Langsmith::Client, "#organizations" do
  let(:api_key) { "fake-api-key" }
  let(:client) { Langsmith::Client.new(api_key: api_key) }
  let(:org_id) { "org_123456" }
  let(:org_name) { "Test Organization" }
  let(:org_data) do
    {
      "id" => org_id,
      "name" => org_name,
      "created_at" => "2023-01-01T00:00:00Z"
    }
  end
  let(:orgs_list) { [org_data] }

  describe "#get_current_organization" do
    before do
      stub_request(:get, "#{Langsmith::DEFAULT_API_URL}/orgs/current")
        .with(
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json"
          }
        )
        .to_return(status: 200, body: org_data.to_json)
    end

    it "gets the current organization" do
      result = client.get_current_organization
      
      expect(result).to eq(org_data)
      expect(result["id"]).to eq(org_id)
      expect(result["name"]).to eq(org_name)
    end
  end

  describe "#list_organizations" do
    before do
      stub_request(:get, "#{Langsmith::DEFAULT_API_URL}/orgs")
        .with(
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json"
          }
        )
        .to_return(status: 200, body: orgs_list.to_json)
    end

    it "lists organizations" do
      result = client.list_organizations
      
      expect(result).to eq(orgs_list)
      expect(result.first["id"]).to eq(org_id)
      expect(result.first["name"]).to eq(org_name)
    end
  end

  describe "#get_organization" do
    before do
      stub_request(:get, "#{Langsmith::DEFAULT_API_URL}/orgs/#{org_id}")
        .with(
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json"
          }
        )
        .to_return(status: 200, body: org_data.to_json)
    end

    it "gets an organization by ID" do
      result = client.get_organization(id: org_id)
      
      expect(result).to eq(org_data)
      expect(result["id"]).to eq(org_id)
      expect(result["name"]).to eq(org_name)
    end
  end
end
