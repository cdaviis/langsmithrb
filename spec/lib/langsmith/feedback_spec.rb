# frozen_string_literal: true

require "spec_helper"

RSpec.describe Langsmith::Feedback do
  let(:api_key) { "fake-api-key" }
  let(:client) { Langsmith::Client.new(api_key: api_key) }
  let(:feedback_data) do
    {
      "id" => "fb_123456",
      "run_id" => "run_123456",
      "key" => "correctness",
      "score" => 0.8,
      "comment" => "This response was mostly correct",
      "created_at" => "2023-01-01T00:00:00Z"
    }
  end
  let(:feedback) { Langsmith::Feedback.new(client, feedback_data) }

  describe "#initialize" do
    it "initializes with the correct attributes" do
      expect(feedback.id).to eq("fb_123456")
      expect(feedback.run_id).to eq("run_123456")
      expect(feedback.key).to eq("correctness")
      expect(feedback.score).to eq(0.8)
      expect(feedback.comment).to eq("This response was mostly correct")
      expect(feedback.created_at).to be_a(Time)
    end

    it "handles missing created_at" do
      data = feedback_data.dup
      data.delete("created_at")
      feedback = Langsmith::Feedback.new(client, data)
      expect(feedback.created_at).to be_nil
    end
  end

  describe "#update" do
    let(:updated_data) do
      {
        "id" => "fb_123456",
        "run_id" => "run_123456",
        "key" => "correctness",
        "score" => 0.9,
        "comment" => "Updated comment",
        "created_at" => "2023-01-01T00:00:00Z"
      }
    end

    before do
      allow(client).to receive(:patch).and_return(updated_data)
    end

    it "updates the feedback score" do
      result = feedback.update(score: 0.9)
      
      expect(client).to have_received(:patch).with("/feedback/fb_123456", {
        score: 0.9
      })
      expect(result).to be_a(Langsmith::Feedback)
      expect(result.score).to eq(0.9)
    end

    it "updates the feedback comment" do
      result = feedback.update(comment: "Updated comment")
      
      expect(client).to have_received(:patch).with("/feedback/fb_123456", {
        comment: "Updated comment"
      })
      expect(result).to be_a(Langsmith::Feedback)
      expect(result.comment).to eq("Updated comment")
    end

    it "updates both score and comment" do
      feedback.update(score: 0.9, comment: "Updated comment")
      
      expect(client).to have_received(:patch).with("/feedback/fb_123456", {
        score: 0.9,
        comment: "Updated comment"
      })
    end
  end

  describe "#delete" do
    before do
      allow(client).to receive(:delete).and_return({ "success" => true })
    end

    it "deletes the feedback" do
      result = feedback.delete
      
      expect(client).to have_received(:delete).with("/feedback/fb_123456")
      expect(result).to be true
    end

    it "handles unsuccessful deletion" do
      allow(client).to receive(:delete).and_return({ "success" => false })
      result = feedback.delete
      
      expect(result).to be false
    end
  end
end

RSpec.describe Langsmith::Client do
  let(:api_key) { "fake-api-key" }
  let(:client) { described_class.new(api_key: api_key) }

  describe "#create_feedback" do
    let(:run_id) { "run_123456" }
    let(:key) { "correctness" }
    let(:score) { 0.8 }
    let(:comment) { "This response was mostly correct" }
    let(:feedback_response) do
      {
        "id" => "fb_123456",
        "run_id" => run_id,
        "key" => key,
        "score" => score,
        "comment" => comment,
        "created_at" => Time.now.iso8601
      }
    end

    before do
      allow(client).to receive(:post).and_return(feedback_response)
    end

    it "creates feedback with required parameters" do
      feedback = client.create_feedback(
        run_id: run_id,
        key: key,
        score: score
      )

      expect(client).to have_received(:post).with("/feedback", {
        run_id: run_id,
        key: key,
        score: score
      })
      expect(feedback).to be_a(Langsmith::Feedback)
      expect(feedback.run_id).to eq(run_id)
      expect(feedback.key).to eq(key)
      expect(feedback.score).to eq(score)
    end

    it "creates feedback with optional comment" do
      feedback = client.create_feedback(
        run_id: run_id,
        key: key,
        score: score,
        comment: comment
      )

      expect(client).to have_received(:post).with("/feedback", {
        run_id: run_id,
        key: key,
        score: score,
        comment: comment
      })
      expect(feedback).to be_a(Langsmith::Feedback)
      expect(feedback.comment).to eq(comment)
    end
  end

  describe "#get_feedback" do
    let(:run_id) { "run_123456" }
    let(:feedback_data) do
      [
        {
          "id" => "fb_123456",
          "run_id" => run_id,
          "key" => "correctness",
          "score" => 0.8,
          "comment" => "This response was mostly correct",
          "created_at" => Time.now.iso8601
        },
        {
          "id" => "fb_789012",
          "run_id" => run_id,
          "key" => "helpfulness",
          "score" => 0.9,
          "comment" => "This response was very helpful",
          "created_at" => Time.now.iso8601
        }
      ]
    end

    before do
      allow(client).to receive(:get).and_return(feedback_data)
    end

    it "retrieves feedback for a run" do
      feedback_list = client.get_feedback(run_id: run_id)

      expect(client).to have_received(:get).with("/feedback", { run_id: run_id })
      expect(feedback_list).to be_an(Array)
      expect(feedback_list.length).to eq(2)
      expect(feedback_list.first).to be_a(Langsmith::Feedback)
      expect(feedback_list.first.run_id).to eq(run_id)
      expect(feedback_list.first.key).to eq("correctness")
      expect(feedback_list.last.key).to eq("helpfulness")
    end
  end
end
