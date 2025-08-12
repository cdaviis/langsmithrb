# frozen_string_literal: true

require "spec_helper"

RSpec.describe Langsmith::Evaluation do
  let(:client) { instance_double(Langsmith::Client) }
  let(:evaluation_id) { "eval_123456" }
  let(:dataset_id) { "ds_123456" }
  let(:evaluator_name) { "test_evaluator" }
  let(:status) { "in_progress" }
  let(:created_at) { Time.now.iso8601 }
  let(:run_ids) { ["run_123", "run_456"] }
  let(:metadata) { { "key" => "value" } }
  
  let(:evaluation_data) do
    {
      "id" => evaluation_id,
      "dataset_id" => dataset_id,
      "evaluator_name" => evaluator_name,
      "status" => status,
      "created_at" => created_at,
      "run_ids" => run_ids,
      "metadata" => metadata
    }
  end
  
  subject(:evaluation) { described_class.new(client, evaluation_data) }
  
  describe "#initialize" do
    it "initializes with the correct attributes" do
      expect(evaluation.id).to eq(evaluation_id)
      expect(evaluation.dataset_id).to eq(dataset_id)
      expect(evaluation.evaluator_name).to eq(evaluator_name)
      expect(evaluation.status).to eq(status)
      expect(evaluation.created_at).to be_a(Time)
      expect(evaluation.run_ids).to eq(run_ids)
      expect(evaluation.metadata).to eq(metadata)
    end
  end
  
  describe "#results" do
    let(:results_data) do
      [
        { "id" => "result_1", "score" => 0.8 },
        { "id" => "result_2", "score" => 0.9 }
      ]
    end
    
    before do
      allow(client).to receive(:get).with("/evaluations/#{evaluation_id}/results", { limit: 100, offset: 0 }).and_return(results_data)
    end
    
    it "returns evaluation results" do
      results = evaluation.results
      expect(results).to eq(results_data)
      expect(client).to have_received(:get).with("/evaluations/#{evaluation_id}/results", { limit: 100, offset: 0 })
    end
    
    it "accepts limit and offset parameters" do
      allow(client).to receive(:get).with("/evaluations/#{evaluation_id}/results", { limit: 50, offset: 10 }).and_return(results_data)
      evaluation.results(limit: 50, offset: 10)
      expect(client).to have_received(:get).with("/evaluations/#{evaluation_id}/results", { limit: 50, offset: 10 })
    end
  end
  
  describe "#refresh_status" do
    let(:updated_status) { "complete" }
    let(:updated_data) do
      evaluation_data.merge("status" => updated_status)
    end
    
    before do
      allow(client).to receive(:get).with("/evaluations/#{evaluation_id}").and_return(updated_data)
    end
    
    it "updates the status and returns it" do
      expect(evaluation.refresh_status).to eq(updated_status)
      expect(evaluation.status).to eq(updated_status)
      expect(evaluation.data).to eq(updated_data)
    end
  end
  
  describe "#completed?" do
    context "when status is complete" do
      before do
        allow(evaluation).to receive(:refresh_status).and_return("complete")
      end
      
      it "returns true" do
        expect(evaluation.completed?).to be true
      end
    end
    
    context "when status is not complete" do
      before do
        allow(evaluation).to receive(:refresh_status).and_return("in_progress")
      end
      
      it "returns false" do
        expect(evaluation.completed?).to be false
      end
    end
  end
  
  describe "#wait_for_completion" do
    context "when evaluation completes within timeout" do
      before do
        # First call returns false, second call returns true
        allow(evaluation).to receive(:completed?).and_return(false, true)
        allow(evaluation).to receive(:sleep)
      end
      
      it "returns true" do
        expect(evaluation.wait_for_completion(timeout: 10, interval: 1)).to be true
        expect(evaluation).to have_received(:sleep).once
      end
    end
    
    context "when evaluation does not complete within timeout" do
      before do
        allow(evaluation).to receive(:completed?).and_return(false)
        allow(evaluation).to receive(:sleep)
        # Mock Time.now to simulate timeout
        allow(Time).to receive(:now).and_return(Time.new(2023, 1, 1), Time.new(2023, 1, 1, 0, 5, 1))
      end
      
      it "returns false" do
        expect(evaluation.wait_for_completion(timeout: 5, interval: 1)).to be false
      end
    end
  end
  
  describe "#update_metadata" do
    let(:new_metadata) { { "new_key" => "new_value" } }
    let(:updated_data) do
      evaluation_data.merge("metadata" => new_metadata)
    end
    
    before do
      allow(client).to receive(:patch).with("/evaluations/#{evaluation_id}", { metadata: new_metadata }).and_return(updated_data)
    end
    
    it "updates the metadata and returns self" do
      result = evaluation.update_metadata(metadata: new_metadata)
      expect(result).to eq(evaluation)
      expect(evaluation.metadata).to eq(new_metadata)
      expect(evaluation.data).to eq(updated_data)
    end
  end
  
  describe "#cancel" do
    before do
      allow(client).to receive(:post).with("/evaluations/#{evaluation_id}/cancel")
      allow(evaluation).to receive(:refresh_status)
    end
    
    it "cancels the evaluation and returns true" do
      expect(evaluation.cancel).to be true
      expect(client).to have_received(:post).with("/evaluations/#{evaluation_id}/cancel")
      expect(evaluation).to have_received(:refresh_status)
    end
  end
  
  describe "#delete" do
    before do
      allow(client).to receive(:delete).with("/evaluations/#{evaluation_id}")
    end
    
    it "deletes the evaluation and returns true" do
      expect(evaluation.delete).to be true
      expect(client).to have_received(:delete).with("/evaluations/#{evaluation_id}")
    end
  end
end
