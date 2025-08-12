# frozen_string_literal: true

require "time"

module Langsmith
  class Run
    attr_reader :id, :name, :run_type, :start_time, :end_time, :status
    attr_reader :inputs, :outputs, :error, :project_name, :trace_id, :parent_run_id

    # Initialize a new Run instance
    #
    # @param client [Langsmith::Client] The LangSmith client
    # @param data [Hash] Run data from the API
    def initialize(client, data)
      @client = client
      @id = data["id"]
      @name = data["name"]
      @run_type = data["run_type"]
      @start_time = data["start_time"] ? Time.parse(data["start_time"]) : Time.now
      @end_time = data["end_time"] ? Time.parse(data["end_time"]) : nil
      @status = data["status"] || "in_progress"
      @inputs = data["inputs"] || {}
      @outputs = data["outputs"] || {}
      @error = data["error"]
      @project_name = data["project_name"]
      @trace_id = data["trace_id"]
      @parent_run_id = data["parent_run_id"]
      @extra = data["extra"] || {}
    end

    # Update the run with outputs and mark it as completed
    #
    # @param outputs [Hash] Output values from the run
    # @return [Langsmith::Run] The updated run
    def end(outputs: nil, error: nil)
      end_time = Time.now
      
      if error
        @client.update_run(run_id: @id, end_time: end_time, error: error)
      else
        @client.update_run(run_id: @id, outputs: outputs, end_time: end_time)
      end
    end

    # Create a child run for this run
    #
    # @param name [String] Name of the child run
    # @param run_type [String] Type of the child run
    # @param inputs [Hash] Input values for the child run
    # @param extra [Hash] Additional metadata for the child run
    # @return [Langsmith::Run] The created child run
    def create_child_run(name:, run_type:, inputs: {}, extra: {})
      child_extra = extra.merge(parent_run_id: @id, trace_id: @trace_id)
      
      data = {
        name: name,
        run_type: run_type,
        inputs: inputs,
        extra: child_extra
      }
      data[:project_name] = @project_name if @project_name

      response = @client.post("/runs", data)
      Langsmith::Run.new(@client, response)
    end

    # Add feedback to this run
    #
    # @param key [String] Feedback key (e.g., "correctness", "helpfulness")
    # @param score [Float] Feedback score (typically 0.0 to 1.0)
    # @param comment [String] Optional comment with the feedback
    # @return [Langsmith::Feedback] The created feedback
    def add_feedback(key:, score:, comment: nil)
      @client.create_feedback(run_id: @id, key: key, score: score, comment: comment)
    end

    # Get all feedback for this run
    #
    # @return [Array<Langsmith::Feedback>] List of feedback for this run
    def get_feedback
      @client.get_feedback(run_id: @id)
    end

    # Get metadata from the run
    #
    # @param key [String] The metadata key to retrieve
    # @return [Object] The metadata value
    def get_metadata(key)
      @extra[key]
    end

    # Check if the run is completed
    #
    # @return [Boolean] True if the run is completed
    def completed?
      !@end_time.nil?
    end

    # Check if the run has an error
    #
    # @return [Boolean] True if the run has an error
    def error?
      !@error.nil?
    end

    # Get the duration of the run in seconds
    #
    # @return [Float] Duration in seconds, or nil if the run is not completed
    def duration
      return nil unless @end_time
      @end_time - @start_time
    end
  end
end
