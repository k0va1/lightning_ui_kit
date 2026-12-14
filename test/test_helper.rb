ENV["RAILS_ENV"] = "test"

require_relative "dummy/config/environment"

require "rails/test_help"
require "view_component/test_case"

module StimulusActionHelpers
  # Every Stimulus action token on the rendered fragment, read from the parsed
  # DOM so the result doesn't depend on how `>` is escaped in attributes.
  def data_actions(result)
    result.css("[data-action]").flat_map { |node| node["data-action"].split }
  end
end

ViewComponent::TestCase.include(StimulusActionHelpers)
