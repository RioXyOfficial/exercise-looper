# frozen_string_literal: true

require_relative "base_model"

class Question < BaseModel

  TABLE_NAME = "questions"
  PRIMARY_KEY = :question_id
  COLUMNS = [:question_id, :question_text, :questionnaire_id, :question_type_id]

  BELONGS_TO = {
    question_type: { model: "QuestionType", foreign_key: :question_type_id },
    questionnaire: { model: "Questionnaire", foreign_key: :questionnaire_id }
  }

  attr_accessor :question_id, :question_text, :questionnaire_id, :question_type_id

  def initialize(question_text:, questionnaire_id:, question_type_id:, question_id: nil)
    @question_id = question_id
    @question_text = question_text
    @questionnaire_id = questionnaire_id
    @question_type_id = question_type_id
  end

end
