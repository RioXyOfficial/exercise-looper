# frozen_string_literal: true

require_relative "base_model"

class Questionnaire < BaseModel
  TABLE_NAME = "questionnaires"
  PRIMARY_KEY = :questionnaire_id
  COLUMNS = [:questionnaire_id, :title, :status]

  HAS_MANY = { questions: { model: "Question", foreign_key: :questionnaire_id } }

  attr_accessor :questionnaire_id, :title, :status

  def initialize(title:, questionnaire_id: nil, status: "editing")
    @questionnaire_id = questionnaire_id
    @title = title
    @status = status
  end
end
