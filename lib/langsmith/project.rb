# frozen_string_literal: true

module Langsmith
  class Project
    attr_reader :id, :name, :description, :created_at, :tenant_id

    # Initialize a new Project instance
    #
    # @param client [Langsmith::Client] The LangSmith client
    # @param data [Hash] Project data from the API
    def initialize(client, data)
      @client = client
      @id = data["id"]
      @name = data["name"]
      @description = data["description"]
      @created_at = data["created_at"] ? Time.parse(data["created_at"]) : nil
      @tenant_id = data["tenant_id"]
    end

    # Create a new run in this project
    #
    # @param name [String] Name of the run
    # @param run_type [String] Type of run (e.g., llm, chain, tool)
    # @param inputs [Hash] Input values for the run
    # @param extra [Hash] Additional metadata for the run
    # @return [Langsmith::Run] The created run
    def create_run(name:, run_type:, inputs: {}, extra: {})
      @client.create_run(name: name, run_type: run_type, project_name: @name, inputs: inputs, extra: extra)
    end

    # List runs in this project
    #
    # @param run_type [String] Filter by run type
    # @param limit [Integer] Maximum number of runs to return
    # @return [Array<Langsmith::Run>] List of runs in this project
    def list_runs(run_type: nil, limit: 100)
      @client.list_runs(project_name: @name, run_type: run_type, limit: limit)
    end
  end
end
