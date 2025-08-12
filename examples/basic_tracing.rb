#!/usr/bin/env ruby
# frozen_string_literal: true

require "langsmithrb"
require "dotenv/load" # Load environment variables from .env file

# Initialize the LangSmith client
client = Langsmith::Client.new(
  api_key: ENV["LANGSMITH_API_KEY"],
  api_url: ENV["LANGSMITH_API_URL"] || "https://api.smith.langchain.com"
)

# Create or get a project
project_name = "ruby-example-project"
begin
  project = client.get_project(name: project_name)
  puts "Using existing project: #{project.name}"
rescue Langsmith::ResourceNotFoundError
  project = client.create_project(
    name: project_name,
    description: "Example project for LangSmith Ruby SDK"
  )
  puts "Created new project: #{project.name}"
end

# Create a parent run to trace the entire process
parent_run = client.create_run(
  name: "parent-run",
  run_type: "chain",
  project_name: project_name,
  inputs: { query: "Tell me about Ruby programming" }
)

begin
  puts "Starting parent run: #{parent_run.id}"
  
  # Create a child run for data retrieval
  retrieval_run = client.create_run(
    name: "data-retrieval",
    run_type: "retriever",
    project_name: project_name,
    inputs: { query: "Ruby programming" },
    parent_run_id: parent_run.id
  )
  
  # Simulate data retrieval
  puts "Retrieving data..."
  sleep(1)
  
  # End the retrieval run with outputs
  retrieval_run.end(
    outputs: {
      documents: [
        { title: "Ruby Basics", content: "Ruby is a dynamic, open-source programming language..." },
        { title: "Ruby on Rails", content: "Ruby on Rails is a web application framework..." }
      ]
    }
  )
  
  # Create a child run for LLM processing
  llm_run = client.create_run(
    name: "llm-processing",
    run_type: "llm",
    project_name: project_name,
    inputs: {
      prompt: "Generate a summary about Ruby programming based on these documents",
      documents: retrieval_run.outputs[:documents]
    },
    parent_run_id: parent_run.id
  )
  
  # Simulate LLM processing
  puts "Processing with LLM..."
  sleep(2)
  
  # End the LLM run with outputs
  llm_run.end(
    outputs: {
      response: "Ruby is a dynamic, open-source programming language known for its simplicity and productivity. Ruby on Rails is a popular web application framework built with Ruby that follows the Model-View-Controller (MVC) pattern."
    }
  )
  
  # End the parent run with the final output
  parent_run.end(
    outputs: {
      result: llm_run.outputs[:response]
    }
  )
  
  puts "Trace completed successfully!"
  puts "Result: #{parent_run.outputs[:result]}"
  puts "View the trace in LangSmith: https://smith.langchain.com/trace/#{parent_run.id}"
  
rescue StandardError => e
  # If an error occurs, end the run with the error
  parent_run.end(error: e.message) unless parent_run.ended?
  puts "Error: #{e.message}"
end
