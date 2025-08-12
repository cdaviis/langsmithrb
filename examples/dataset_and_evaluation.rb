#!/usr/bin/env ruby
# frozen_string_literal: true

require "langsmithrb"
require "dotenv/load" # Load environment variables from .env file

# Initialize the LangSmith client
client = Langsmith::Client.new(
  api_key: ENV["LANGSMITH_API_KEY"],
  api_url: ENV["LANGSMITH_API_URL"] || "https://api.smith.langchain.com"
)

# Create a dataset for question-answering examples
dataset_name = "ruby-qa-dataset"
begin
  dataset = client.get_dataset(name: dataset_name)
  puts "Using existing dataset: #{dataset.name}"
rescue Langsmith::ResourceNotFoundError
  dataset = client.create_dataset(
    name: dataset_name,
    description: "Question-answering examples for Ruby programming"
  )
  puts "Created new dataset: #{dataset.name}"
end

# Add examples to the dataset if it's empty
if dataset.list_examples(limit: 1).empty?
  puts "Adding examples to dataset..."
  
  examples = [
    {
      inputs: { question: "What is Ruby?" },
      outputs: { answer: "Ruby is a dynamic, open-source programming language with a focus on simplicity and productivity." }
    },
    {
      inputs: { question: "Who created Ruby?" },
      outputs: { answer: "Ruby was created by Yukihiro Matsumoto (also known as Matz) in the mid-1990s in Japan." }
    },
    {
      inputs: { question: "What is Ruby on Rails?" },
      outputs: { answer: "Ruby on Rails is a web application framework written in Ruby that follows the Model-View-Controller (MVC) pattern." }
    },
    {
      inputs: { question: "What are gems in Ruby?" },
      outputs: { answer: "Gems are packages or libraries in Ruby that provide specific functionality. They are managed by RubyGems, Ruby's package manager." }
    }
  ]
  
  examples.each do |example|
    dataset.create_example(
      inputs: example[:inputs],
      outputs: example[:outputs]
    )
  end
  
  puts "Added #{examples.size} examples to the dataset."
end

# Create a project for our evaluation runs
project_name = "ruby-evaluation-project"
begin
  project = client.get_project(name: project_name)
  puts "Using existing project: #{project.name}"
rescue Langsmith::ResourceNotFoundError
  project = client.create_project(
    name: project_name,
    description: "Project for evaluating Ruby QA responses"
  )
  puts "Created new project: #{project.name}"
end

# Create runs for each example in the dataset
puts "Creating runs for evaluation..."
run_ids = []

dataset.list_examples.each do |example|
  question = example.inputs["question"]
  
  # Create a run simulating an LLM response
  run = client.create_run(
    name: "qa-response",
    run_type: "llm",
    project_name: project_name,
    inputs: { question: question }
  )
  
  # Simulate different quality responses for demonstration
  case question
  when "What is Ruby?"
    response = "Ruby is a dynamic, interpreted programming language created in the 1990s."
  when "Who created Ruby?"
    response = "Ruby was created by Yukihiro Matsumoto (Matz) in Japan."
  when "What is Ruby on Rails?"
    response = "Ruby on Rails is a popular web framework for building web applications."
  when "What are gems in Ruby?"
    response = "Gems are Ruby's package management system for distributing libraries and programs."
  end
  
  # End the run with the response
  run.end(outputs: { answer: response })
  
  run_ids << run.id
  puts "Created run for question: '#{question}'"
end

# Create an evaluation run using the "correctness" evaluator
puts "Creating evaluation run..."
evaluation = dataset.create_evaluation_run(
  evaluator_name: "correctness",
  run_ids: run_ids
)

puts "Evaluation created with ID: #{evaluation.id}"
puts "Waiting for evaluation to complete (this may take a minute)..."

# Wait for the evaluation to complete (with timeout)
if evaluation.wait_for_completion(timeout: 300)
  puts "Evaluation completed!"
  
  # Get and display the results
  results = evaluation.results
  puts "\nEvaluation Results:"
  puts "===================="
  
  results.each do |result|
    puts "Question: #{result.input['question']}"
    puts "Response: #{result.output['answer']}"
    puts "Reference: #{result.reference['answer']}"
    puts "Score: #{result.score}"
    puts "Feedback: #{result.feedback}"
    puts "-------------------"
  end
  
  # Calculate average score
  average_score = results.sum { |r| r.score.to_f } / results.size
  puts "\nAverage Score: #{average_score.round(2)}"
else
  puts "Evaluation timed out. Check the LangSmith UI for results."
end

puts "View the evaluation in LangSmith: https://smith.langchain.com/projects/#{project_name}/evaluations"
