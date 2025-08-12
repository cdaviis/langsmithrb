# frozen_string_literal: true

require "spec_helper"

RSpec.describe Langsmith::Project do
  let(:api_key) { "fake-api-key" }
  let(:client) { instance_double(Langsmith::Client) }
  let(:project_data) do
    {
      "id" => "proj_123456",
      "name" => "Test Project",
      "description" => "A test project",
      "created_at" => "2023-01-01T00:00:00Z",
      "tenant_id" => "tenant_123456"
    }
  end
  let(:project) { Langsmith::Project.new(client, project_data) }

  describe "#initialize" do
    it "initializes with the correct attributes" do
      expect(project.id).to eq("proj_123456")
      expect(project.name).to eq("Test Project")
      expect(project.description).to eq("A test project")
      expect(project.created_at).to be_a(Time)
      expect(project.tenant_id).to eq("tenant_123456")
    end

    it "handles missing created_at" do
      data = project_data.dup
      data.delete("created_at")
      project = Langsmith::Project.new(client, data)
      expect(project.created_at).to be_nil
    end
  end

  describe "#create_run" do
    let(:name) { "test_run" }
    let(:run_type) { "llm" }
    let(:inputs) { { "prompt" => "Hello, world!" } }
    let(:extra) { { "metadata" => { "source" => "test" } } }
    let(:run_data) do
      {
        "id" => "run_123456",
        "name" => name,
        "run_type" => run_type,
        "project_name" => project.name,
        "inputs" => inputs,
        "extra" => extra,
        "start_time" => Time.now.iso8601
      }
    end
    let(:run) { Langsmith::Run.new(client, run_data) }

    before do
      allow(client).to receive(:create_run).and_return(run)
    end

    it "creates a run in the project" do
      expect(client).to receive(:create_run).with(
        name: name,
        run_type: run_type,
        project_name: project.name,
        inputs: inputs,
        extra: extra
      )
      
      result = project.create_run(
        name: name,
        run_type: run_type,
        inputs: inputs,
        extra: extra
      )
      
      expect(result).to be_a(Langsmith::Run)
      expect(result.name).to eq(name)
      expect(result.run_type).to eq(run_type)
      expect(result.project_name).to eq(project.name)
    end

    it "creates a run with minimal parameters" do
      expect(client).to receive(:create_run).with(
        name: name,
        run_type: run_type,
        project_name: project.name,
        inputs: {},
        extra: {}
      )
      
      project.create_run(name: name, run_type: run_type)
    end
  end

  describe "#list_runs" do
    let(:runs_data) do
      [
        {
          "id" => "run_123456",
          "name" => "test_run_1",
          "run_type" => "llm",
          "project_name" => project.name,
          "start_time" => Time.now.iso8601
        },
        {
          "id" => "run_789012",
          "name" => "test_run_2",
          "run_type" => "chain",
          "project_name" => project.name,
          "start_time" => Time.now.iso8601
        }
      ]
    end
    let(:runs) { runs_data.map { |data| Langsmith::Run.new(client, data) } }

    before do
      allow(client).to receive(:list_runs).and_return(runs)
    end

    it "lists runs in the project with default parameters" do
      expect(client).to receive(:list_runs).with(
        project_name: project.name,
        run_type: nil,
        limit: 100
      )
      
      result = project.list_runs
      
      expect(result).to be_an(Array)
      expect(result.length).to eq(2)
      expect(result.first).to be_a(Langsmith::Run)
      expect(result.first.project_name).to eq(project.name)
    end

    it "lists runs with run_type filter" do
      run_type = "llm"
      
      expect(client).to receive(:list_runs).with(
        project_name: project.name,
        run_type: run_type,
        limit: 100
      )
      
      project.list_runs(run_type: run_type)
    end

    it "lists runs with custom limit" do
      limit = 50
      
      expect(client).to receive(:list_runs).with(
        project_name: project.name,
        run_type: nil,
        limit: limit
      )
      
      project.list_runs(limit: limit)
    end
  end
end
