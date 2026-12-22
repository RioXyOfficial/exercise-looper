# frozen_string_literal: true

require_relative "base_model"

class Answer < BaseModel
  TABLE_NAME = "answers"
  PRIMARY_KEY = :answer_id

  COLUMNS = [
    :answer_id,
    :submission_id,
    :question_id,
    :answer_text,
    :created_at,
    :updated_at
  ].freeze

  INSERT_COLUMNS = [
    :submission_id,
    :question_id,
    :answer_text
  ].freeze

  attr_accessor :answer_id, :submission_id, :question_id, :answer_text, :created_at, :updated_at

  def initialize(question_id:, answer_id: nil, submission_id: nil, answer_text: nil, created_at: nil, updated_at: nil)

    @answer_id = answer_id
    @submission_id = submission_id
    @question_id = question_id
    @answer_text = answer_text
    @created_at = created_at
    @updated_at = updated_at
  end
end