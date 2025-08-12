# frozen_string_literal: true

require "webmock_helper"

RSpec.describe Langsmith::Client, "#settings" do
  let(:api_key) { "fake-api-key" }
  let(:client) { Langsmith::Client.new(api_key: api_key) }
  let(:settings_data) do
    {
      "default_project_id" => "proj_123456",
      "default_dataset_id" => "ds_123456",
      "ui_settings" => {
        "theme" => "dark",
        "sidebar_collapsed" => false
      },
      "notification_settings" => {
        "email_alerts" => true,
        "slack_alerts" => false
      }
    }
  end
  let(:updated_settings_data) do
    settings_data.merge(
      "ui_settings" => {
        "theme" => "light",
        "sidebar_collapsed" => true
      }
    )
  end

  describe "#get_settings" do
    before do
      stub_request(:get, "#{Langsmith::DEFAULT_API_URL}/settings")
        .with(
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json",
            "Accept" => "*/*",
            "Accept-Encoding" => "gzip;q=1.0,deflate;q=0.6,identity;q=0.3",
            "User-Agent" => "Faraday v2.13.4"
          }
        )
        .to_return(status: 200, body: settings_data.to_json)
    end

    it "gets settings" do
      result = client.get_settings
      
      expect(result).to eq(settings_data)
      expect(result["default_project_id"]).to eq("proj_123456")
      expect(result["ui_settings"]["theme"]).to eq("dark")
      expect(result["notification_settings"]["email_alerts"]).to eq(true)
    end
  end

  describe "#update_settings" do
    let(:update_settings) do
      {
        "ui_settings" => {
          "theme" => "light",
          "sidebar_collapsed" => true
        }
      }
    end

    before do
      stub_request(:patch, "#{Langsmith::DEFAULT_API_URL}/settings")
        .with(
          body: update_settings.to_json,
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json",
            "Accept" => "*/*",
            "Accept-Encoding" => "gzip;q=1.0,deflate;q=0.6,identity;q=0.3",
            "User-Agent" => "Faraday v2.13.4"
          }
        )
        .to_return(status: 200, body: updated_settings_data.to_json)
    end

    it "updates settings" do
      result = client.update_settings(settings: update_settings)
      
      expect(result).to eq(updated_settings_data)
      expect(result["ui_settings"]["theme"]).to eq("light")
      expect(result["ui_settings"]["sidebar_collapsed"]).to eq(true)
      expect(result["notification_settings"]["email_alerts"]).to eq(true)
    end
  end
end
