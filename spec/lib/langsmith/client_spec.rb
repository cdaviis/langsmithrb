# frozen_string_literal: true

require "spec_helper"

RSpec.describe Langsmith::Client do
  let(:api_key) { "test_api_key" }
  let(:api_url) { "https://api.smith.langchain.com" }
  let(:client) { described_class.new(api_key: api_key, api_url: api_url) }

  describe "#initialize" do
    context "when api_key is provided" do
      it "initializes with the provided api_key" do
        expect(client.api_key).to eq(api_key)
      end
    end

    context "when api_url is provided" do
      it "initializes with the provided api_url" do
        expect(client.api_url).to eq(api_url)
      end
    end
  end

  describe "#create_run" do
    let(:name) { "test_run" }
    let(:run_type) { "llm" }
    let(:project_name) { "test_project" }
    let(:inputs) { { "input" => "test input" } }
    let(:extra) { { "metadata" => { "key" => "value" } } }
    let(:run_response) do
      {
        "id" => "run_123456",
        "name" => name,
        "run_type" => run_type,
        "project_name" => project_name,
        "inputs" => inputs,
        "extra" => extra,
        "start_time" => Time.now.iso8601,
        "end_time" => nil,
        "error" => nil,
        "outputs" => nil
      }
    end

    before do
      allow(client).to receive(:post).and_return(run_response)
    end

    it "creates a new run" do
      run = client.create_run(
        name: name,
        run_type: run_type,
        project_name: project_name,
        inputs: inputs,
        extra: extra
      )

      expect(client).to have_received(:post).with("/runs", {
        name: name,
        run_type: run_type,
        project_name: project_name,
        inputs: inputs,
        extra: extra
      })
      expect(run).to be_a(Langsmith::Run)
      expect(run.id).to eq("run_123456")
      expect(run.name).to eq(name)
      expect(run.run_type).to eq(run_type)
      expect(run.project_name).to eq(project_name)
    end
  end

  describe "#update_run" do
    let(:run_id) { "run_123456" }
    let(:end_time) { Time.now }
    let(:outputs) { { "output" => "test output" } }
    let(:error) { nil }
    let(:run_response) do
      {
        "id" => run_id,
        "end_time" => end_time.iso8601,
        "outputs" => outputs,
        "error" => error
      }
    end

    before do
      allow(client).to receive(:patch).and_return(run_response)
    end

    it "updates a run" do
      run = client.update_run(
        run_id: run_id,
        end_time: end_time,
        outputs: outputs,
        error: error
      )

      expect(client).to have_received(:patch).with("/runs/#{run_id}", {
        end_time: end_time.iso8601,
        outputs: outputs
      })
      expect(run).to be_a(Langsmith::Run)
      expect(run.id).to eq(run_id)
      expect(run.end_time).to be_a(Time)
      expect(run.outputs).to eq(outputs)
    end
  end

  describe "#get_run" do
    let(:run_id) { "run_123456" }
    let(:run_response) do
      {
        "id" => run_id,
        "name" => "test_run",
        "run_type" => "llm",
        "project_name" => "test_project",
        "start_time" => Time.now.iso8601,
        "end_time" => Time.now.iso8601,
        "inputs" => { "input" => "test input" },
        "outputs" => { "output" => "test output" }
      }
    end

    before do
      allow(client).to receive(:get).and_return(run_response)
    end

    it "retrieves a run by ID" do
      run = client.get_run(run_id: run_id)

      expect(client).to have_received(:get).with("/runs/#{run_id}")
      expect(run).to be_a(Langsmith::Run)
      expect(run.id).to eq(run_id)
    end
  end

  describe "#list_runs" do
    let(:project_name) { "test_project" }
    let(:runs_response) do
      [
        {
          "id" => "run_123456",
          "name" => "test_run_1",
          "run_type" => "llm",
          "project_name" => project_name,
          "start_time" => Time.now.iso8601
        },
        {
          "id" => "run_789012",
          "name" => "test_run_2",
          "run_type" => "chain",
          "project_name" => project_name,
          "start_time" => Time.now.iso8601
        }
      ]
    end

    before do
      allow(client).to receive(:get).and_return(runs_response)
    end

    it "lists runs with optional filters" do
      runs = client.list_runs(project_name: project_name)

      expect(client).to have_received(:get).with("/runs", hash_including({
        project_name: project_name,
        limit: 100
      }))
      expect(runs).to be_an(Array)
      expect(runs.length).to eq(2)
      expect(runs.first).to be_a(Langsmith::Run)
      expect(runs.first.project_name).to eq(project_name)
    end
  end

  describe "#create_project" do
    let(:name) { "test_project" }
    let(:description) { "Test project description" }
    let(:project_response) do
      {
        "id" => "proj_123456",
        "name" => name,
        "description" => description,
        "created_at" => Time.now.iso8601
      }
    end

    before do
      allow(client).to receive(:post).and_return(project_response)
    end

    it "creates a new project" do
      project = client.create_project(
        name: name,
        description: description
      )

      expect(client).to have_received(:post).with("/projects", {
        name: name,
        description: description
      })
      expect(project).to be_a(Langsmith::Project)
      expect(project.name).to eq(name)
      expect(project.description).to eq(description)
    end
  end

  describe "#get_project" do
    let(:name) { "test_project" }
    let(:project_response) do
      {
        "id" => "proj_123456",
        "name" => name,
        "description" => "Test project description",
        "created_at" => Time.now.iso8601
      }
    end

    before do
      allow(client).to receive(:get).and_return(project_response)
    end

    it "retrieves a project by name" do
      project = client.get_project(name: name)

      expect(client).to have_received(:get).with("/projects/#{name}")
      expect(project).to be_a(Langsmith::Project)
      expect(project.name).to eq(name)
    end
  end

  describe "#list_projects" do
    let(:projects_response) do
      [
        {
          "id" => "proj_123456",
          "name" => "test_project_1",
          "description" => "Test project 1",
          "created_at" => Time.now.iso8601
        },
        {
          "id" => "proj_789012",
          "name" => "test_project_2",
          "description" => "Test project 2",
          "created_at" => Time.now.iso8601
        }
      ]
    end

    before do
      allow(client).to receive(:get).and_return(projects_response)
    end

    it "lists projects" do
      projects = client.list_projects

      expect(client).to have_received(:get).with("/projects", anything)
      expect(projects).to be_an(Array)
      expect(projects.length).to eq(2)
      expect(projects.first).to be_a(Langsmith::Project)
      expect(projects.first.name).to eq("test_project_1")
    end
  end

  describe "#create_dataset" do
    let(:name) { "test_dataset" }
    let(:description) { "Test dataset description" }
    let(:dataset_response) do
      {
        "id" => "ds_123456",
        "name" => name,
        "description" => description,
        "created_at" => Time.now.iso8601
      }
    end

    before do
      allow(client).to receive(:post).and_return(dataset_response)
    end

    it "creates a new dataset" do
      dataset = client.create_dataset(
        name: name,
        description: description
      )

      expect(client).to have_received(:post).with("/datasets", {
        name: name,
        description: description
      })
      expect(dataset).to be_a(Langsmith::Dataset)
      expect(dataset.name).to eq(name)
      expect(dataset.description).to eq(description)
    end
  end

  describe "#get_dataset" do
    let(:dataset_name) { "test_dataset" }
    let(:dataset_response) do
      {
        "id" => "ds_123456",
        "name" => dataset_name,
        "description" => "Test dataset description",
        "created_at" => Time.now.iso8601
      }
    end

    before do
      allow(client).to receive(:get).and_return(dataset_response)
    end

    it "retrieves a dataset by name" do
      dataset = client.get_dataset(name: dataset_name)

      expect(client).to have_received(:get).with("/datasets/#{dataset_name}")
      expect(dataset).to be_a(Langsmith::Dataset)
      expect(dataset.name).to eq(dataset_name)
    end
  end

  describe "#list_datasets" do
    let(:datasets_response) do
      [
        {
          "id" => "ds_123456",
          "name" => "test_dataset_1",
          "description" => "Test dataset 1",
          "created_at" => Time.now.iso8601
        },
        {
          "id" => "ds_789012",
          "name" => "test_dataset_2",
          "description" => "Test dataset 2",
          "created_at" => Time.now.iso8601
        }
      ]
    end

    before do
      allow(client).to receive(:get).and_return(datasets_response)
    end

    it "lists datasets with default parameters" do
      datasets = client.list_datasets

      expect(client).to have_received(:get).with("/datasets", {
        limit: 100,
        offset: 0
      })
      expect(datasets).to be_an(Array)
      expect(datasets.length).to eq(2)
      expect(datasets.first).to be_a(Langsmith::Dataset)
    end

    it "lists datasets with name filter" do
      client.list_datasets(name: "test_dataset")

      expect(client).to have_received(:get).with("/datasets", {
        limit: 100,
        offset: 0,
        name: "test_dataset"
      })
    end

    it "lists datasets with name_contains filter" do
      client.list_datasets(name_contains: "test")

      expect(client).to have_received(:get).with("/datasets", {
        limit: 100,
        offset: 0,
        name_contains: "test"
      })
    end
  end

  describe "#list_evaluations" do
    let(:evaluations_data) do
      [
        {
          "id" => "eval_123456",
          "dataset_id" => "ds_123456",
          "evaluator_name" => "test_evaluator",
          "status" => "complete",
          "created_at" => "2023-01-01T00:00:00Z"
        },
        {
          "id" => "eval_789012",
          "dataset_id" => "ds_123456",
          "evaluator_name" => "test_evaluator",
          "status" => "pending",
          "created_at" => "2023-01-02T00:00:00Z"
        }
      ]
    end

    before do
      allow(client).to receive(:get).and_return(evaluations_data)
    end

    it "lists evaluations with default parameters" do
      evaluations = client.list_evaluations
      
      expect(client).to have_received(:get).with("/evaluations", {
        limit: 100,
        offset: 0
      })
      expect(evaluations.length).to eq(2)
      expect(evaluations.first).to be_a(Langsmith::Evaluation)
    end

    it "lists evaluations with dataset_id filter" do
      client.list_evaluations(dataset_id: "ds_123456")
      
      expect(client).to have_received(:get).with("/evaluations", {
        limit: 100,
        offset: 0,
        dataset_id: "ds_123456"
      })
    end

    it "lists evaluations with run_id filter" do
      client.list_evaluations(run_id: "run_123456")
      
      expect(client).to have_received(:get).with("/evaluations", {
        limit: 100,
        offset: 0,
        run_id: "run_123456"
      })
    end

    it "lists evaluations with status filter" do
      client.list_evaluations(status: "complete")
      
      expect(client).to have_received(:get).with("/evaluations", {
        limit: 100,
        offset: 0,
        status: "complete"
      })
    end
    
    it "lists evaluations with evaluator_name filter" do
      client.list_evaluations(evaluator_name: "test_evaluator")
      
      expect(client).to have_received(:get).with("/evaluations", {
        limit: 100,
        offset: 0,
        evaluator_name: "test_evaluator"
      })
    end
  end
  
  describe "#get_evaluation" do
    let(:evaluation_id) { "eval_123456" }
    let(:evaluation_response) do
      {
        "id" => evaluation_id,
        "dataset_id" => "ds_123456",
        "evaluator_name" => "test_evaluator",
        "status" => "complete",
        "created_at" => Time.now.iso8601,
        "run_ids" => ["run_123", "run_456"],
        "metadata" => { "key" => "value" }
      }
    end
    
    before do
      allow(client).to receive(:get).and_return(evaluation_response)
    end
    
    it "retrieves an evaluation by ID" do
      evaluation = client.get_evaluation(id: evaluation_id)
      
      expect(client).to have_received(:get).with("/evaluations/#{evaluation_id}")
      expect(evaluation).to be_a(Langsmith::Evaluation)
      expect(evaluation.id).to eq(evaluation_id)
      expect(evaluation.dataset_id).to eq("ds_123456")
      expect(evaluation.evaluator_name).to eq("test_evaluator")
    end
  end
  
  describe "#update_evaluation_metadata" do
    let(:evaluation_id) { "eval_123456" }
    let(:metadata) { { "new_key" => "new_value" } }
    let(:evaluation_response) do
      {
        "id" => evaluation_id,
        "metadata" => metadata,
        "dataset_id" => "ds_123456",
        "evaluator_name" => "test_evaluator",
        "status" => "complete",
        "created_at" => Time.now.iso8601
      }
    end
    
    before do
      allow(client).to receive(:patch).and_return(evaluation_response)
    end
    
    it "updates an evaluation's metadata" do
      evaluation = client.update_evaluation_metadata(id: evaluation_id, metadata: metadata)
      
      expect(client).to have_received(:patch).with("/evaluations/#{evaluation_id}", { metadata: metadata })
      expect(evaluation).to be_a(Langsmith::Evaluation)
      expect(evaluation.id).to eq(evaluation_id)
      expect(evaluation.metadata).to eq(metadata)
    end
  end
  
  describe "#cancel_evaluation" do
    let(:evaluation_id) { "eval_123456" }
    let(:evaluation_response) do
      {
        "id" => evaluation_id,
        "status" => "cancelled",
        "dataset_id" => "ds_123456",
        "evaluator_name" => "test_evaluator",
        "created_at" => Time.now.iso8601
      }
    end
    
    before do
      allow(client).to receive(:post).and_return(evaluation_response)
    end
    
    it "cancels an evaluation" do
      evaluation = client.cancel_evaluation(id: evaluation_id)
      
      expect(client).to have_received(:post).with("/evaluations/#{evaluation_id}/cancel")
      expect(evaluation).to be_a(Langsmith::Evaluation)
      expect(evaluation.id).to eq(evaluation_id)
      expect(evaluation.status).to eq("cancelled")
    end
  end
  
  describe "#delete_evaluation" do
    let(:evaluation_id) { "eval_123456" }
    
    before do
      allow(client).to receive(:delete).and_return({})
    end
    
    it "deletes an evaluation" do
      result = client.delete_evaluation(id: evaluation_id)
      
      expect(client).to have_received(:delete).with("/evaluations/#{evaluation_id}")
      expect(result).to be true
    end
  end
end
