# frozen_string_literal: true

require "time"

module Langsmith
  class Evaluation
    attr_reader :id, :dataset_id, :evaluator_name, :status, :created_at, :run_ids, :metadata, :data

    # Initialize a new Evaluation instance
    #
    # @param client [Langsmith::Client] The LangSmith client
    # @param data [Hash] Evaluation data from the API
    def initialize(client, data)
      @client = client
      @id = data[:id] || data["id"]
      @dataset_id = data[:dataset_id] || data["dataset_id"]
      @evaluator_name = data[:evaluator_name] || data["evaluator_name"]
      @status = data[:status] || data["status"]
      created_at_value = data[:created_at] || data["created_at"]
      @created_at = created_at_value ? Time.parse(created_at_value) : nil
      @run_ids = data[:run_ids] || data["run_ids"] || []
      @metadata = data[:metadata] || data["metadata"] || {}
      @data = data
    end

    # Get the results of this evaluation
    #
    # @param limit [Integer] Maximum number of results to return
    # @param offset [Integer] Number of results to skip
    # @return [Array<Hash>] Evaluation results
    def results(limit: 100, offset: 0)
      params = {
        limit: limit,
        offset: offset
      }
      @client.get("/evaluations/#{@id}/results", params)
    end

    # Get the status of this evaluation
    #
    # @return [String] Current status of the evaluation
    def refresh_status
      response = @client.get("/evaluations/#{@id}")
      @status = response[:status] || response["status"]
      @data = response
      @status
    end

    # Check if the evaluation is completed
    #
    # @return [Boolean] True if the evaluation is completed
    def completed?
      refresh_status == "complete"
    end

    # Wait for the evaluation to complete
    #
    # @param timeout [Integer] Maximum time to wait in seconds
    # @param interval [Integer] Time between status checks in seconds
    # @return [Boolean] True if the evaluation completed within the timeout
    def wait_for_completion(timeout: 300, interval: 5)
      start_time = Time.now
      
      while Time.now - start_time < timeout
        return true if completed?
        sleep(interval)
      end
      
      false
    end
    
    # Update this evaluation's metadata
    #
    # @param metadata [Hash] New metadata for the evaluation
    # @return [Langsmith::Evaluation] The updated evaluation
    def update_metadata(metadata:)
      data = { metadata: metadata }
      response = @client.patch("/evaluations/#{@id}", data)
      @metadata = response[:metadata] || response["metadata"]
      @data = response
      self
    end
    
    # Cancel this evaluation
    #
    # @return [Boolean] True if successful
    def cancel
      @client.post("/evaluations/#{@id}/cancel")
      refresh_status
      true
    end
    
    # Delete this evaluation
    #
    # @return [Boolean] True if successful
    def delete
      @client.delete("/evaluations/#{@id}")
      true
    end
  end
end
