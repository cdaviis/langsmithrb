# frozen_string_literal: true

require "spec_helper"
require "webmock_helper"

RSpec.describe Langsmith::Client do
  let(:api_key) { "test-api-key" }
  let(:api_url) { "https://api.smith.langchain.com" }
  let(:client) { described_class.new(api_key: api_key, api_url: api_url) }

  describe "#list_team_members" do
    let(:limit) { 50 }
    let(:offset) { 10 }
    let(:organization_id) { "org-id-1" }
    let(:response_body) do
      [
        {
          "id" => "user-id-1",
          "email" => "user1@example.com",
          "name" => "User One",
          "role" => "admin",
          "joined_at" => "2023-01-01T00:00:00Z"
        },
        {
          "id" => "user-id-2",
          "email" => "user2@example.com",
          "name" => "User Two",
          "role" => "member",
          "joined_at" => "2023-01-02T00:00:00Z"
        }
      ]
    end

    context "with organization_id" do
      before do
        stub_request(:get, "#{api_url}/team/members")
          .with(
            query: { limit: limit, offset: offset, organization_id: organization_id },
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

      it "sends the correct request with organization_id and returns the response" do
        result = client.list_team_members(organization_id: organization_id, limit: limit, offset: offset)
        expect(result).to eq(response_body)
      end
    end

    context "without organization_id" do
      before do
        stub_request(:get, "#{api_url}/team/members")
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

      it "sends the correct request without organization_id and returns the response" do
        result = client.list_team_members(limit: limit, offset: offset)
        expect(result).to eq(response_body)
      end
    end
  end

  describe "#invite_team_member" do
    let(:email) { "newuser@example.com" }
    let(:role) { "member" }
    let(:organization_id) { "org-id-1" }
    
    context "with organization_id" do
      let(:expected_body) do
        {
          email: email,
          role: role,
          organization_id: organization_id
        }
      end
      let(:response_body) do
        {
          "id" => "invitation-id-1",
          "email" => email,
          "role" => role,
          "organization_id" => organization_id,
          "status" => "pending",
          "created_at" => "2023-01-03T00:00:00Z"
        }
      end

      before do
        stub_request(:post, "#{api_url}/team/invite")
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

      it "sends the correct request with organization_id and returns the response" do
        result = client.invite_team_member(email: email, role: role, organization_id: organization_id)
        expect(result).to eq(response_body)
      end
    end

    context "without organization_id" do
      let(:expected_body) do
        {
          email: email,
          role: role
        }
      end
      let(:response_body) do
        {
          "id" => "invitation-id-1",
          "email" => email,
          "role" => role,
          "status" => "pending",
          "created_at" => "2023-01-03T00:00:00Z"
        }
      end

      before do
        stub_request(:post, "#{api_url}/team/invite")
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

      it "sends the correct request without organization_id and returns the response" do
        result = client.invite_team_member(email: email, role: role)
        expect(result).to eq(response_body)
      end
    end
  end

  describe "#remove_team_member" do
    let(:user_id) { "user-id-1" }
    let(:organization_id) { "org-id-1" }
    
    context "with organization_id" do
      let(:expected_body) do
        {
          user_id: user_id,
          organization_id: organization_id
        }
      end
      let(:response_body) do
        {
          "success" => true
        }
      end

      before do
        stub_request(:post, "#{api_url}/team/remove")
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

      it "sends the correct request with organization_id and returns true" do
        result = client.remove_team_member(user_id: user_id, organization_id: organization_id)
        expect(result).to eq(true)
      end
    end

    context "without organization_id" do
      let(:expected_body) do
        {
          user_id: user_id
        }
      end
      let(:response_body) do
        {
          "success" => true
        }
      end

      before do
        stub_request(:post, "#{api_url}/team/remove")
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

      it "sends the correct request without organization_id and returns true" do
        result = client.remove_team_member(user_id: user_id)
        expect(result).to eq(true)
      end
    end
  end
end
