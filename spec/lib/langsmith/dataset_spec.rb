# frozen_string_literal: true

require "spec_helper"

RSpec.describe Langsmith::Dataset do
  let(:api_key) { "fake-api-key" }
  let(:client) { Langsmith::Client.new(api_key: api_key) }
  let(:dataset_data) do
    {
      "id" => "ds_123456",
      "name" => "Test Dataset",
      "description" => "A test dataset",
      "created_at" => "2023-01-01T00:00:00Z",
      "tenant_id" => "tenant_123456"
    }
  end
  let(:dataset) { Langsmith::Dataset.new(client, dataset_data) }

  describe "#initialize" do
    it "initializes with the correct attributes" do
      expect(dataset.id).to eq("ds_123456")
      expect(dataset.name).to eq("Test Dataset")
      expect(dataset.description).to eq("A test dataset")
      expect(dataset.created_at).to be_a(Time)
      expect(dataset.tenant_id).to eq("tenant_123456")
    end

    it "handles symbol keys in data" do
      data = {
        id: "ds_123456",
        name: "Test Dataset",
        description: "A test dataset",
        created_at: "2023-01-01T00:00:00Z",
        tenant_id: "tenant_123456"
      }
      dataset = Langsmith::Dataset.new(client, data)
      expect(dataset.id).to eq("ds_123456")
      expect(dataset.name).to eq("Test Dataset")
    end
  end

  describe "#create_example" do
    let(:example_data) do
      {
        "id" => "ex_123456",
        "dataset_id" => "ds_123456",
        "inputs" => { "query" => "test query" },
        "outputs" => { "response" => "test response" },
        "created_at" => "2023-01-01T00:00:00Z"
      }
    end

    before do
      allow(client).to receive(:post).and_return(example_data)
    end

    it "creates an example with inputs and outputs" do
      inputs = { "query" => "test query" }
      outputs = { "response" => "test response" }
      
      example = dataset.create_example(inputs: inputs, outputs: outputs)
      
      expect(client).to have_received(:post).with("/examples", {
        dataset_id: "ds_123456",
        inputs: inputs,
        outputs: outputs
      })
      expect(example).to be_a(Langsmith::Example)
      expect(example.id).to eq("ex_123456")
      expect(example.inputs).to eq({ "query" => "test query" })
      expect(example.outputs).to eq({ "response" => "test response" })
    end

    it "creates an example with metadata" do
      inputs = { "query" => "test query" }
      metadata = { "source" => "test" }
      
      dataset.create_example(inputs: inputs, metadata: metadata)
      
      expect(client).to have_received(:post).with("/examples", {
        dataset_id: "ds_123456",
        inputs: inputs,
        metadata: metadata
      })
    end
  end

  describe "#get_example" do
    let(:example_data) do
      {
        "id" => "ex_123456",
        "dataset_id" => "ds_123456",
        "inputs" => { "query" => "test query" },
        "outputs" => { "response" => "test response" },
        "created_at" => "2023-01-01T00:00:00Z"
      }
    end

    before do
      allow(client).to receive(:get).and_return(example_data)
    end

    it "gets an example by ID" do
      example = dataset.get_example(example_id: "ex_123456")
      
      expect(client).to have_received(:get).with("/examples/ex_123456")
      expect(example).to be_a(Langsmith::Example)
      expect(example.id).to eq("ex_123456")
    end
  end

  describe "#list_examples" do
    let(:examples_data) do
      [
        {
          "id" => "ex_123456",
          "dataset_id" => "ds_123456",
          "inputs" => { "query" => "test query 1" },
          "outputs" => { "response" => "test response 1" },
          "created_at" => "2023-01-01T00:00:00Z"
        },
        {
          "id" => "ex_789012",
          "dataset_id" => "ds_123456",
          "inputs" => { "query" => "test query 2" },
          "outputs" => { "response" => "test response 2" },
          "created_at" => "2023-01-02T00:00:00Z"
        }
      ]
    end

    before do
      allow(client).to receive(:get).and_return(examples_data)
    end

    it "lists examples with default parameters" do
      examples = dataset.list_examples
      
      expect(client).to have_received(:get).with("/examples", {
        dataset_id: "ds_123456",
        limit: 100,
        offset: 0
      })
      expect(examples.length).to eq(2)
      expect(examples.first).to be_a(Langsmith::Example)
      expect(examples.first.id).to eq("ex_123456")
    end

    it "lists examples with custom limit and offset" do
      dataset.list_examples(limit: 50, offset: 10)
      
      expect(client).to have_received(:get).with("/examples", {
        dataset_id: "ds_123456",
        limit: 50,
        offset: 10
      })
    end
  end
  
  describe "#create_examples_batch" do
    let(:batch_examples_data) do
      [
        {
          "id" => "ex_batch1",
          "dataset_id" => "ds_123456",
          "inputs" => { "query" => "batch query 1" },
          "outputs" => { "response" => "batch response 1" },
          "created_at" => "2023-01-01T00:00:00Z"
        },
        {
          "id" => "ex_batch2",
          "dataset_id" => "ds_123456",
          "inputs" => { "query" => "batch query 2" },
          "outputs" => { "response" => "batch response 2" },
          "created_at" => "2023-01-02T00:00:00Z"
        }
      ]
    end
    
    let(:examples_to_create) do
      [
        { inputs: { "query" => "batch query 1" }, outputs: { "response" => "batch response 1" } },
        { inputs: { "query" => "batch query 2" }, outputs: { "response" => "batch response 2" } }
      ]
    end

    it "creates multiple examples in batch" do
      expect(client).to receive(:create_examples_batch).with(
        dataset_id: "ds_123456",
        examples: examples_to_create
      ).and_return(batch_examples_data.map { |data| Langsmith::Example.new(client, data) })
      
      examples = dataset.create_examples_batch(examples: examples_to_create)
      
      expect(examples.length).to eq(2)
      expect(examples.first).to be_a(Langsmith::Example)
      expect(examples.first.id).to eq("ex_batch1")
      expect(examples.last.id).to eq("ex_batch2")
    end
  end

  describe "#create_evaluation_run" do
    let(:evaluation_data) do
      {
        "id" => "eval_123456",
        "dataset_id" => "ds_123456",
        "evaluator_name" => "test_evaluator",
        "run_ids" => ["run_123", "run_456"],
        "status" => "pending",
        "created_at" => "2023-01-01T00:00:00Z"
      }
    end

    before do
      allow(client).to receive(:post).and_return(evaluation_data)
    end

    it "creates an evaluation run" do
      run_ids = ["run_123", "run_456"]
      evaluation = dataset.create_evaluation_run(evaluator_name: "test_evaluator", run_ids: run_ids)
      
      expect(client).to have_received(:post).with("/evaluations", {
        dataset_id: "ds_123456",
        evaluator_name: "test_evaluator",
        run_ids: run_ids
      })
      expect(evaluation).to be_a(Langsmith::Evaluation)
      expect(evaluation.id).to eq("eval_123456")
      expect(evaluation.evaluator_name).to eq("test_evaluator")
    end

    it "creates an evaluation run with metadata" do
      run_ids = ["run_123", "run_456"]
      metadata = { "priority" => "high" }
      
      dataset.create_evaluation_run(evaluator_name: "test_evaluator", run_ids: run_ids, metadata: metadata)
      
      expect(client).to have_received(:post).with("/evaluations", {
        dataset_id: "ds_123456",
        evaluator_name: "test_evaluator",
        run_ids: run_ids,
        metadata: metadata
      })
    end
  end

  describe "#list_evaluation_runs" do
    let(:evaluations_data) do
      [
        {
          "id" => "eval_123456",
          "dataset_id" => "ds_123456",
          "evaluator_name" => "test_evaluator_1",
          "status" => "complete",
          "created_at" => "2023-01-01T00:00:00Z"
        },
        {
          "id" => "eval_789012",
          "dataset_id" => "ds_123456",
          "evaluator_name" => "test_evaluator_2",
          "status" => "pending",
          "created_at" => "2023-01-02T00:00:00Z"
        }
      ]
    end

    before do
      allow(client).to receive(:get).and_return(evaluations_data)
    end

    it "lists evaluation runs with default parameters" do
      evaluations = dataset.list_evaluation_runs
      
      expect(client).to have_received(:get).with("/evaluations", {
        dataset_id: "ds_123456",
        limit: 100,
        offset: 0
      })
      expect(evaluations.length).to eq(2)
      expect(evaluations.first).to be_a(Langsmith::Evaluation)
      expect(evaluations.first.id).to eq("eval_123456")
    end

    it "lists evaluation runs with custom limit and offset" do
      dataset.list_evaluation_runs(limit: 50, offset: 10)
      
      expect(client).to have_received(:get).with("/evaluations", {
        dataset_id: "ds_123456",
        limit: 50,
        offset: 10
      })
    end
  end

  describe "#update" do
    let(:updated_data) do
      {
        "id" => "ds_123456",
        "name" => "Updated Dataset",
        "description" => "Updated description",
        "created_at" => "2023-01-01T00:00:00Z",
        "tenant_id" => "tenant_123456"
      }
    end

    before do
      allow(client).to receive(:patch).and_return(updated_data)
    end

    it "updates the dataset name" do
      result = dataset.update(name: "Updated Dataset")
      
      expect(client).to have_received(:patch).with("/datasets/ds_123456", {
        name: "Updated Dataset"
      })
      expect(result).to eq(dataset)
      expect(dataset.name).to eq("Updated Dataset")
    end

    it "updates the dataset description" do
      result = dataset.update(description: "Updated description")
      
      expect(client).to have_received(:patch).with("/datasets/ds_123456", {
        description: "Updated description"
      })
      expect(result).to eq(dataset)
      expect(dataset.description).to eq("Updated description")
    end
  end

  describe "#delete" do
    before do
      allow(client).to receive(:delete).and_return({})
    end

    it "deletes the dataset" do
      result = dataset.delete
      
      expect(client).to have_received(:delete).with("/datasets/ds_123456")
      expect(result).to be true
    end
  end
end
