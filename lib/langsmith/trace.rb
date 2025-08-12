# frozen_string_literal: true

module Langsmith
  class Trace
    attr_reader :id, :name, :start_time, :end_time, :runs

    # Initialize a new Trace instance
    #
    # @param client [Langsmith::Client] The LangSmith client
    # @param trace_id [String] ID of the trace
    def initialize(client, trace_id)
      @client = client
      @id = trace_id
      @runs = []
      refresh
    end

    # Refresh the trace data from the API
    #
    # @return [Langsmith::Trace] The updated trace
    def refresh
      response = @client.get("/traces/#{@id}")
      @name = response["name"]
      @start_time = response["start_time"] ? Time.parse(response["start_time"]) : nil
      @end_time = response["end_time"] ? Time.parse(response["end_time"]) : nil
      
      # Get all runs associated with this trace
      runs_response = @client.get("/runs", { trace_id: @id })
      @runs = runs_response.map { |run_data| Langsmith::Run.new(@client, run_data) }
      
      self
    end

    # Get the root run of this trace
    #
    # @return [Langsmith::Run] The root run
    def root_run
      @runs.find { |run| run.parent_run_id.nil? }
    end

    # Get child runs of a specific run
    #
    # @param parent_run_id [String] ID of the parent run
    # @return [Array<Langsmith::Run>] Child runs
    def child_runs(parent_run_id)
      @runs.select { |run| run.parent_run_id == parent_run_id }
    end

    # Check if the trace is completed
    #
    # @return [Boolean] True if the trace is completed
    def completed?
      !@end_time.nil?
    end

    # Get the duration of the trace in seconds
    #
    # @return [Float] Duration in seconds, or nil if the trace is not completed
    def duration
      return nil unless @end_time && @start_time
      @end_time - @start_time
    end

    # Get a hierarchical representation of the trace
    #
    # @return [Hash] Hierarchical representation of the trace
    def to_hierarchy
      root = root_run
      return {} unless root

      build_hierarchy(root)
    end

    private

    def build_hierarchy(run)
      children = child_runs(run.id)
      
      result = {
        id: run.id,
        name: run.name,
        run_type: run.run_type,
        start_time: run.start_time,
        end_time: run.end_time,
        status: run.status,
        inputs: run.inputs,
        outputs: run.outputs,
        error: run.error
      }
      
      result[:children] = children.map { |child| build_hierarchy(child) } unless children.empty?
      
      result
    end
  end
end
