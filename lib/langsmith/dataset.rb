# frozen_string_literal: true

require "time"

module Langsmith
  class Dataset
    attr_reader :id, :name, :description, :created_at, :tenant_id, :data

    # Initialize a new Dataset instance
    #
    # @param client [Langsmith::Client] The LangSmith client
    # @param data [Hash] Dataset data from the API
    def initialize(client, data)
      @client = client
      @id = data[:id] || data["id"]
      @name = data[:name] || data["name"]
      @description = data[:description] || data["description"]
      created_at_value = data[:created_at] || data["created_at"]
      @created_at = created_at_value ? Time.parse(created_at_value) : nil
      @tenant_id = data[:tenant_id] || data["tenant_id"]
      @data = data
    end

    # Create a new example in this dataset
    #
    # @param inputs [Hash] Input values for the example
    # @param outputs [Hash, nil] Output values for the example (optional)
    # @param metadata [Hash, nil] Additional metadata for the example (optional)
    # @return [Langsmith::Example] The created example
    def create_example(inputs:, outputs: nil, metadata: nil)
      data = {
        dataset_id: @id,
        inputs: inputs
      }
      data[:outputs] = outputs if outputs
      data[:metadata] = metadata if metadata
      
      response = @client.post("/examples", data)
      Example.new(@client, response)
    end

    # Get a specific example by ID
    #
    # @param example_id [String] ID of the example to get
    # @return [Langsmith::Example] The requested example
    def get_example(example_id:)
      response = @client.get("/examples/#{example_id}")
      Example.new(@client, response)
    end

    # List examples in this dataset
    #
    # @param limit [Integer] Maximum number of examples to return
    # @param offset [Integer] Number of examples to skip
    # @return [Array<Langsmith::Example>] List of examples in this dataset
    def list_examples(limit: 100, offset: 0)
      params = {
        dataset_id: @id,
        limit: limit,
        offset: offset
      }
      response = @client.get("/examples", params)
      response.map { |example_data| Example.new(@client, example_data) }
    end
    
    # Create multiple examples in batch
    #
    # @param examples [Array<Hash>] Array of example data, each containing :inputs and optionally :outputs and :metadata
    # @return [Array<Example>] The created examples
    def create_examples_batch(examples:)
      @client.create_examples_batch(dataset_id: @id, examples: examples)
    end

    # Create a new evaluation run on this dataset
    #
    # @param evaluator_name [String] Name of the evaluator to use
    # @param run_ids [Array<String>] IDs of runs to evaluate
    # @param metadata [Hash, nil] Additional metadata for the evaluation (optional)
    # @return [Langsmith::Evaluation] The created evaluation run
    def create_evaluation_run(evaluator_name:, run_ids:, metadata: nil)
      data = {
        dataset_id: @id,
        evaluator_name: evaluator_name,
        run_ids: run_ids
      }
      data[:metadata] = metadata if metadata
      
      response = @client.post("/evaluations", data)
      Evaluation.new(@client, response)
    end

    # List evaluation runs for this dataset
    #
    # @param limit [Integer] Maximum number of evaluation runs to return
    # @param offset [Integer] Number of evaluation runs to skip
    # @return [Array<Langsmith::Evaluation>] List of evaluation runs for this dataset
    def list_evaluation_runs(limit: 100, offset: 0)
      params = {
        dataset_id: @id,
        limit: limit,
        offset: offset
      }
      response = @client.get("/evaluations", params)
      response.map { |eval_data| Evaluation.new(@client, eval_data) }
    end

    # Update this dataset
    #
    # @param name [String, nil] New name for the dataset (optional)
    # @param description [String, nil] New description for the dataset (optional)
    # @return [Langsmith::Dataset] The updated dataset
    def update(name: nil, description: nil)
      data = {}
      data[:name] = name if name
      data[:description] = description if description
      
      response = @client.patch("/datasets/#{@id}", data)
      @name = response[:name] || response["name"] if name
      @description = response[:description] || response["description"] if description
      @data = response
      self
    end

    # Delete this dataset
    #
    # @return [Boolean] True if successful
    def delete
      @client.delete("/datasets/#{@id}")
      true
    end
  end

  # Example class to represent dataset examples
  class Example
    attr_reader :id, :dataset_id, :inputs, :outputs, :metadata, :created_at

    def initialize(client, data)
      @client = client
      @id = data[:id] || data["id"]
      @dataset_id = data[:dataset_id] || data["dataset_id"]
      @inputs = data[:inputs] || data["inputs"]
      @outputs = data[:outputs] || data["outputs"]
      @metadata = data[:metadata] || data["metadata"]
      created_at_value = data[:created_at] || data["created_at"]
      @created_at = created_at_value ? Time.parse(created_at_value) : nil
      @data = data
    end

    # Update this example
    #
    # @param inputs [Hash, nil] New input values (optional)
    # @param outputs [Hash, nil] New output values (optional)
    # @param metadata [Hash, nil] New metadata (optional)
    # @return [Langsmith::Example] The updated example
    def update(inputs: nil, outputs: nil, metadata: nil)
      data = {}
      data[:inputs] = inputs if inputs
      data[:outputs] = outputs if outputs
      data[:metadata] = metadata if metadata
      
      response = @client.patch("/examples/#{@id}", data)
      @inputs = response[:inputs] || response["inputs"] if inputs
      @outputs = response[:outputs] || response["outputs"] if outputs
      @metadata = response[:metadata] || response["metadata"] if metadata
      @data = response
      self
    end

    # Delete this example
    #
    # @return [Boolean] True if successful
    def delete
      @client.delete("/examples/#{@id}")
      true
    end
  end
end
