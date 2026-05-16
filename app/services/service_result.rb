# frozen_string_literal: true

class ServiceResult
  attr_reader :error

  def initialize(success:, error: nil, **attributes)
    @success = success
    @error = error
    attributes.each { |key, value| instance_variable_set("@#{key}", value) }
    self.class.send(:attr_reader, *attributes.keys)
  end

  def success?
    @success
  end

  def failure?
    !@success
  end

  def self.success(**attributes)
    new(success: true, **attributes)
  end

  def self.failure(error)
    new(success: false, error: error)
  end
end
