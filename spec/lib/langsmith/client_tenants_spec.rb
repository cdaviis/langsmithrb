# frozen_string_literal: true

require "webmock_helper"

RSpec.describe Langsmith::Client, "#tenants" do
  let(:api_key) { "fake-api-key" }
  let(:client) { Langsmith::Client.new(api_key: api_key) }
  let(:tenant_id) { "tenant_123456" }
  let(:tenant_name) { "Test Tenant" }
  let(:tenant_config) { { "feature_flags" => { "advanced_analytics" => true } } }
  let(:tenant_data) do
    {
      "id" => tenant_id,
      "name" => tenant_name,
      "config" => tenant_config,
      "created_at" => "2023-01-01T00:00:00Z"
    }
  end
  let(:tenants_list) { [tenant_data] }

  describe "#get_tenant" do
    before do
      stub_request(:get, "#{Langsmith::DEFAULT_API_URL}/tenant/#{tenant_id}")
        .with(
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json"
          }
        )
        .to_return(status: 200, body: tenant_data.to_json)
    end

    it "gets a tenant by ID" do
      result = client.get_tenant(id: tenant_id)
      
      expect(result).to eq(tenant_data)
      expect(result["id"]).to eq(tenant_id)
      expect(result["name"]).to eq(tenant_name)
      expect(result["config"]).to eq(tenant_config)
    end
  end

  describe "#list_tenants" do
    before do
      stub_request(:get, "#{Langsmith::DEFAULT_API_URL}/tenant")
        .with(
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json"
          }
        )
        .to_return(status: 200, body: tenants_list.to_json)
    end

    it "lists tenants" do
      result = client.list_tenants
      
      expect(result).to eq(tenants_list)
      expect(result.first["id"]).to eq(tenant_id)
      expect(result.first["name"]).to eq(tenant_name)
    end
  end

  describe "#create_tenant" do
    before do
      stub_request(:post, "#{Langsmith::DEFAULT_API_URL}/tenant")
        .with(
          body: {
            name: tenant_name,
            config: tenant_config
          }.to_json,
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json"
          }
        )
        .to_return(status: 200, body: tenant_data.to_json)
    end

    it "creates a tenant" do
      result = client.create_tenant(name: tenant_name, config: tenant_config)
      
      expect(result).to eq(tenant_data)
      expect(result["id"]).to eq(tenant_id)
      expect(result["name"]).to eq(tenant_name)
      expect(result["config"]).to eq(tenant_config)
    end
  end

  describe "#update_tenant" do
    let(:updated_name) { "Updated Tenant Name" }
    let(:updated_config) { { "feature_flags" => { "advanced_analytics" => false } } }
    let(:updated_tenant_data) do
      tenant_data.merge(
        "name" => updated_name,
        "config" => updated_config
      )
    end

    before do
      stub_request(:patch, "#{Langsmith::DEFAULT_API_URL}/tenant/#{tenant_id}")
        .with(
          body: {
            name: updated_name,
            config: updated_config
          }.to_json,
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json"
          }
        )
        .to_return(status: 200, body: updated_tenant_data.to_json)
    end

    it "updates a tenant" do
      result = client.update_tenant(
        id: tenant_id,
        name: updated_name,
        config: updated_config
      )
      
      expect(result).to eq(updated_tenant_data)
      expect(result["id"]).to eq(tenant_id)
      expect(result["name"]).to eq(updated_name)
      expect(result["config"]).to eq(updated_config)
    end

    it "updates a tenant with partial data" do
      stub_request(:patch, "#{Langsmith::DEFAULT_API_URL}/tenant/#{tenant_id}")
        .with(
          body: {
            name: updated_name
          }.to_json,
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json"
          }
        )
        .to_return(status: 200, body: updated_tenant_data.to_json)

      result = client.update_tenant(id: tenant_id, name: updated_name)
      
      expect(result).to eq(updated_tenant_data)
    end
  end
end
