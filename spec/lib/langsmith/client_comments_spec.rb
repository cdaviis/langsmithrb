# frozen_string_literal: true

require "webmock_helper"

RSpec.describe Langsmith::Client, "#comments" do
  let(:api_key) { "fake-api-key" }
  let(:client) { Langsmith::Client.new(api_key: api_key) }
  let(:run_id) { "run_123456" }
  let(:comment_id) { "comment_123456" }
  let(:comment_text) { "This is a test comment" }
  let(:comment_metadata) { { "source" => "test" } }
  let(:comment_data) do
    {
      "id" => comment_id,
      "run_id" => run_id,
      "comment" => comment_text,
      "metadata" => comment_metadata,
      "created_at" => "2023-01-01T00:00:00Z"
    }
  end
  let(:comments_list) { [comment_data] }

  describe "#create_run_comment" do
    before do
      stub_request(:post, "#{Langsmith::DEFAULT_API_URL}/runs/#{run_id}/comments")
        .with(
          body: {
            comment: comment_text,
            metadata: comment_metadata
          }.to_json,
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json",
            "Accept" => "*/*",
            "Accept-Encoding" => "gzip;q=1.0,deflate;q=0.6,identity;q=0.3",
            "User-Agent" => "Faraday v2.13.4"
          }
        )
        .to_return(status: 200, body: comment_data.to_json)
    end

    it "creates a run comment" do
      result = client.create_run_comment(
        run_id: run_id,
        comment: comment_text,
        metadata: comment_metadata
      )
      
      expect(result).to eq(comment_data)
      expect(result["id"]).to eq(comment_id)
      expect(result["run_id"]).to eq(run_id)
      expect(result["comment"]).to eq(comment_text)
      expect(result["metadata"]).to eq(comment_metadata)
    end

    it "creates a run comment without metadata" do
      stub_request(:post, "#{Langsmith::DEFAULT_API_URL}/runs/#{run_id}/comments")
        .with(
          body: {
            comment: comment_text
          }.to_json,
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json",
            "Accept" => "*/*",
            "Accept-Encoding" => "gzip;q=1.0,deflate;q=0.6,identity;q=0.3",
            "User-Agent" => "Faraday v2.13.4"
          }
        )
        .to_return(status: 200, body: comment_data.to_json)

      result = client.create_run_comment(
        run_id: run_id,
        comment: comment_text
      )
      
      expect(result).to eq(comment_data)
    end
  end

  describe "#list_run_comments" do
    before do
      stub_request(:get, "#{Langsmith::DEFAULT_API_URL}/runs/#{run_id}/comments")
        .with(
          query: {
            limit: 100,
            offset: 0
          },
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json",
            "Accept" => "*/*",
            "Accept-Encoding" => "gzip;q=1.0,deflate;q=0.6,identity;q=0.3",
            "User-Agent" => "Faraday v2.13.4"
          }
        )
        .to_return(status: 200, body: comments_list.to_json)
    end

    it "lists run comments with default parameters" do
      result = client.list_run_comments(run_id: run_id)
      
      expect(result).to eq(comments_list)
      expect(result.first["id"]).to eq(comment_id)
      expect(result.first["run_id"]).to eq(run_id)
    end

    it "lists run comments with custom parameters" do
      stub_request(:get, "#{Langsmith::DEFAULT_API_URL}/runs/#{run_id}/comments")
        .with(
          query: {
            limit: 50,
            offset: 10
          },
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json",
            "Accept" => "*/*",
            "Accept-Encoding" => "gzip;q=1.0,deflate;q=0.6,identity;q=0.3",
            "User-Agent" => "Faraday v2.13.4"
          }
        )
        .to_return(status: 200, body: comments_list.to_json)

      result = client.list_run_comments(run_id: run_id, limit: 50, offset: 10)
      
      expect(result).to eq(comments_list)
    end
  end

  describe "#delete_comment" do
    before do
      stub_request(:delete, "#{Langsmith::DEFAULT_API_URL}/comments/#{comment_id}")
        .with(
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json",
            "Accept" => "*/*",
            "Accept-Encoding" => "gzip;q=1.0,deflate;q=0.6,identity;q=0.3",
            "User-Agent" => "Faraday v2.13.4"
          }
        )
        .to_return(status: 200, body: "{}")
    end

    it "deletes a comment" do
      result = client.delete_comment(comment_id: comment_id)
      
      expect(result).to be true
    end
  end
end
