# frozen_string_literal: true

module Langsmith
  class Feedback
    attr_reader :id, :run_id, :key, :score, :comment, :created_at

    # Initialize a new Feedback instance
    #
    # @param client [Langsmith::Client] The LangSmith client
    # @param data [Hash] Feedback data from the API
    def initialize(client, data)
      @client = client
      @id = data["id"]
      @run_id = data["run_id"]
      @key = data["key"]
      @score = data["score"]
      @comment = data["comment"]
      @created_at = data["created_at"] ? Time.parse(data["created_at"]) : nil
    end

    # Update this feedback
    #
    # @param score [Float] New feedback score
    # @param comment [String] New feedback comment
    # @return [Langsmith::Feedback] The updated feedback
    def update(score: nil, comment: nil)
      data = {}
      data[:score] = score if score
      data[:comment] = comment if comment

      response = @client.patch("/feedback/#{@id}", data)
      Langsmith::Feedback.new(@client, response)
    end

    # Delete this feedback
    #
    # @return [Boolean] True if the feedback was deleted successfully
    def delete
      response = @client.delete("/feedback/#{@id}")
      response["success"] == true
    end
  end
end
