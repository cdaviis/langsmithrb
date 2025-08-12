# frozen_string_literal: true

require "spec_helper"

RSpec.describe Langsmith::Example do
  let(:api_key) { "fake-api-key" }
  let(:client) { Langsmith::Client.new(api_key: api_key) }
  let(:example_data) do
    {
      "id" => "ex_123456",
      "dataset_id" => "ds_123456",
      "inputs" => { "query" => "test query" },
      "outputs" => { "response" => "test response" },
      "metadata" => { "source" => "test" },
      "created_at" => "2023-01-01T00:00:00Z"
    }
  end
  let(:example) { Langsmith::Example.new(client, example_data) }

  describe "#initialize" do
    it "initializes with the correct attributes" do
      expect(example.id).to eq("ex_123456")
      expect(example.dataset_id).to eq("ds_123456")
      expect(example.inputs).to eq({ "query" => "test query" })
      expect(example.outputs).to eq({ "response" => "test response" })
      expect(example.metadata).to eq({ "source" => "test" })
      expect(example.created_at).to be_a(Time)
    end

    it "handles symbol keys in data" do
      data = {
        id: "ex_123456",
        dataset_id: "ds_123456",
        inputs: { query: "test query" },
        outputs: { response: "test response" },
        metadata: { source: "test" },
        created_at: "2023-01-01T00:00:00Z"
      }
      example = Langsmith::Example.new(client, data)
      expect(example.id).to eq("ex_123456")
      expect(example.inputs).to eq({ query: "test query" })
    end
  end

  describe "#update" do
    let(:updated_data) do
      {
        "id" => "ex_123456",
        "dataset_id" => "ds_123456",
        "inputs" => { "query" => "updated query" },
        "outputs" => { "response" => "updated response" },
        "metadata" => { "source" => "updated" },
        "created_at" => "2023-01-01T00:00:00Z"
      }
    end

    before do
      allow(client).to receive(:patch).and_return(updated_data)
    end

    it "updates the example inputs" do
      new_inputs = { "query" => "updated query" }
      result = example.update(inputs: new_inputs)
      
      expect(client).to have_received(:patch).with("/examples/ex_123456", {
        inputs: new_inputs
      })
      expect(result).to eq(example)
      expect(example.inputs).to eq({ "query" => "updated query" })
    end

    it "updates the example outputs" do
      new_outputs = { "response" => "updated response" }
      result = example.update(outputs: new_outputs)
      
      expect(client).to have_received(:patch).with("/examples/ex_123456", {
        outputs: new_outputs
      })
      expect(result).to eq(example)
      expect(example.outputs).to eq({ "response" => "updated response" })
    end

    it "updates the example metadata" do
      new_metadata = { "source" => "updated" }
      result = example.update(metadata: new_metadata)
      
      expect(client).to have_received(:patch).with("/examples/ex_123456", {
        metadata: new_metadata
      })
      expect(result).to eq(example)
      expect(example.metadata).to eq({ "source" => "updated" })
    end

    it "updates multiple fields at once" do
      new_inputs = { "query" => "updated query" }
      new_outputs = { "response" => "updated response" }
      
      example.update(inputs: new_inputs, outputs: new_outputs)
      
      expect(client).to have_received(:patch).with("/examples/ex_123456", {
        inputs: new_inputs,
        outputs: new_outputs
      })
    end
  end

  describe "#delete" do
    before do
      allow(client).to receive(:delete).and_return({})
    end

    it "deletes the example" do
      result = example.delete
      
      expect(client).to have_received(:delete).with("/examples/ex_123456")
      expect(result).to be true
    end
  end
end
