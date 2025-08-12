# frozen_string_literal: true

require "spec_helper"

RSpec.describe Langsmith::Run do
  let(:client) { instance_double(Langsmith::Client) }
  let(:run_data) do
    {
      "id" => "run_123",
      "name" => "test_run",
      "run_type" => "llm",
      "start_time" => Time.now.iso8601,
      "end_time" => nil,
      "status" => "in_progress",
      "inputs" => { "prompt" => "Hello, world!" },
      "outputs" => {},
      "error" => nil,
      "project_name" => "test_project",
      "trace_id" => "trace_123",
      "parent_run_id" => nil,
      "extra" => { "metadata" => { "source" => "test" } }
    }
  end
  let(:run) { described_class.new(client, run_data) }

  describe "#initialize" do
    it "initializes with the provided data" do
      expect(run.id).to eq("run_123")
      expect(run.name).to eq("test_run")
      expect(run.run_type).to eq("llm")
      expect(run.status).to eq("in_progress")
      expect(run.inputs).to eq({ "prompt" => "Hello, world!" })
      expect(run.project_name).to eq("test_project")
      expect(run.trace_id).to eq("trace_123")
      expect(run.parent_run_id).to be_nil
    end
  end

  describe "#end" do
    let(:outputs) { { "result" => "Hello, world!" } }
    let(:updated_run_data) { run_data.merge("outputs" => outputs, "end_time" => Time.now.iso8601) }
    let(:updated_run) { described_class.new(client, updated_run_data) }

    before do
      allow(client).to receive(:update_run).and_return(updated_run)
    end

    it "updates the run with outputs and marks it as completed" do
      expect(client).to receive(:update_run).with(
        run_id: run.id,
        outputs: outputs,
        end_time: instance_of(Time)
      )
      
      run.end(outputs: outputs)
    end

    context "when there is an error" do
      let(:error) { "Something went wrong" }
      let(:error_run_data) { run_data.merge("error" => error, "end_time" => Time.now.iso8601) }
      let(:error_run) { described_class.new(client, error_run_data) }

      before do
        allow(client).to receive(:update_run).and_return(error_run)
      end

      it "updates the run with an error" do
        expect(client).to receive(:update_run).with(
          run_id: run.id,
          end_time: instance_of(Time),
          error: error
        )
        
        run.end(error: error)
      end
    end
  end

  describe "#create_child_run" do
    let(:child_name) { "child_run" }
    let(:child_run_type) { "chain" }
    let(:child_inputs) { { "input" => "test" } }
    let(:child_extra) { { "metadata" => { "source" => "child" } } }
    let(:child_run_data) do
      {
        "id" => "child_run_123",
        "name" => child_name,
        "run_type" => child_run_type,
        "parent_run_id" => run.id,
        "trace_id" => run.trace_id
      }
    end
    let(:child_run) { described_class.new(client, child_run_data) }

    before do
      allow(client).to receive(:post).and_return(child_run_data)
    end

    it "creates a child run" do
      expect(client).to receive(:post).with(
        "/runs",
        {
          name: child_name,
          run_type: child_run_type,
          inputs: child_inputs,
          extra: hash_including(parent_run_id: run.id, trace_id: run.trace_id),
          project_name: run.project_name
        }
      )
      
      run.create_child_run(
        name: child_name,
        run_type: child_run_type,
        inputs: child_inputs,
        extra: child_extra
      )
    end
  end

  describe "#add_feedback" do
    let(:key) { "correctness" }
    let(:score) { 0.9 }
    let(:comment) { "Great response!" }
    let(:feedback_data) do
      {
        "id" => "feedback_123",
        "run_id" => run.id,
        "key" => key,
        "score" => score,
        "comment" => comment
      }
    end
    let(:feedback) { Langsmith::Feedback.new(client, feedback_data) }

    before do
      allow(client).to receive(:create_feedback).and_return(feedback)
    end

    it "adds feedback to the run" do
      expect(client).to receive(:create_feedback).with(
        run_id: run.id,
        key: key,
        score: score,
        comment: comment
      )
      
      run.add_feedback(key: key, score: score, comment: comment)
    end
  end

  describe "#get_feedback" do
    let(:feedback_data) do
      [
        {
          "id" => "feedback_123",
          "run_id" => run.id,
          "key" => "correctness",
          "score" => 0.9,
          "comment" => "Great response!"
        }
      ]
    end
    let(:feedback) { [Langsmith::Feedback.new(client, feedback_data.first)] }

    before do
      allow(client).to receive(:get_feedback).and_return(feedback)
    end

    it "gets feedback for the run" do
      expect(client).to receive(:get_feedback).with(run_id: run.id)
      
      run.get_feedback
    end
  end

  describe "#get_metadata" do
    it "gets metadata from the run" do
      expect(run.get_metadata("metadata")).to eq({ "source" => "test" })
    end
  end

  describe "#completed?" do
    context "when end_time is nil" do
      it "returns false" do
        expect(run.completed?).to be false
      end
    end

    context "when end_time is not nil" do
      let(:completed_run_data) { run_data.merge("end_time" => Time.now.iso8601) }
      let(:completed_run) { described_class.new(client, completed_run_data) }

      it "returns true" do
        expect(completed_run.completed?).to be true
      end
    end
  end

  describe "#error?" do
    context "when error is nil" do
      it "returns false" do
        expect(run.error?).to be false
      end
    end

    context "when error is not nil" do
      let(:error_run_data) { run_data.merge("error" => "Something went wrong") }
      let(:error_run) { described_class.new(client, error_run_data) }

      it "returns true" do
        expect(error_run.error?).to be true
      end
    end
  end

  describe "#duration" do
    context "when end_time is nil" do
      it "returns nil" do
        expect(run.duration).to be_nil
      end
    end

    context "when end_time is not nil" do
      let(:start_time) { Time.now }
      let(:end_time) { start_time + 5 }
      let(:completed_run_data) do
        run_data.merge(
          "start_time" => start_time.iso8601,
          "end_time" => end_time.iso8601
        )
      end
      let(:completed_run) { described_class.new(client, completed_run_data) }

      it "returns the duration in seconds" do
        expect(completed_run.duration).to be_within(0.1).of(5.0)
      end
    end
  end
end
