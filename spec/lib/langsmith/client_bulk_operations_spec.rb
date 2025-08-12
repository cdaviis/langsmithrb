# frozen_string_literal: true

require "spec_helper"
require "webmock_helper"

RSpec.describe Langsmith::Client do
  let(:api_key) { "test-api-key" }
  let(:api_url) { "https://api.smith.langchain.com" }
  let(:client) { described_class.new(api_key: api_key, api_url: api_url) }

  describe "#bulk_tag_runs" do
    let(:run_ids) { ["run-id-1", "run-id-2"] }
    let(:tag_ids) { ["tag-id-1", "tag-id-2"] }
    let(:expected_body) do
      {
        run_ids: run_ids,
        tag_ids: tag_ids
      }
    end
    let(:response_body) do
      {
        "success" => true,
        "tagged_count" => 2
      }
    end

    before do
      stub_request(:post, "#{api_url}/runs/bulk/tag")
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
      result = client.bulk_tag_runs(run_ids: run_ids, tag_ids: tag_ids)
      expect(result).to eq(response_body)
    end
  end

  describe "#bulk_untag_runs" do
    let(:run_ids) { ["run-id-1", "run-id-2"] }
    let(:tag_ids) { ["tag-id-1", "tag-id-2"] }
    let(:expected_body) do
      {
        run_ids: run_ids,
        tag_ids: tag_ids
      }
    end
    let(:response_body) do
      {
        "success" => true,
        "untagged_count" => 2
      }
    end

    before do
      stub_request(:post, "#{api_url}/runs/bulk/untag")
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
      result = client.bulk_untag_runs(run_ids: run_ids, tag_ids: tag_ids)
      expect(result).to eq(response_body)
    end
  end

  describe "#bulk_delete_runs" do
    let(:run_ids) { ["run-id-1", "run-id-2"] }
    let(:expected_body) do
      {
        run_ids: run_ids
      }
    end
    let(:response_body) do
      {
        "success" => true,
        "deleted_count" => 2
      }
    end

    before do
      stub_request(:post, "#{api_url}/runs/bulk/delete")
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
      result = client.bulk_delete_runs(run_ids: run_ids)
      expect(result).to eq(response_body)
    end
  end
end
