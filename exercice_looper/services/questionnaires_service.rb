# frozen_string_literal: true

require "set"

require_relative "../models/question"
require_relative "../models/questionnaire"

class QuestionnairesService
  def create_questionnaire(title)
    Questionnaire.create(title: title).questionnaire_id
  end

  def update_questionnaire(questionnaire_id, status)
    Questionnaire.update(questionnaire_id, { status: status })
  end

  def fetch_all_questionnaires
    questionnaires = Questionnaire.all
    return [] if questionnaires.empty?

    questionnaire_ids_with_questions = Question.distinct_values(:questionnaire_id).to_set
    questionnaires.map do |questionnaire|
      has_questions = questionnaire_ids_with_questions.include?(questionnaire.questionnaire_id)
      questionnaire_attributes(questionnaire).merge("has_questions" => has_questions ? 1 : 0)
    end
  end

  def fetch_questionnaire_by_questionnaire_id(questionnaire_id)
    questionnaire = Questionnaire.find(questionnaire_id)
    return unless questionnaire

    questionnaire_attributes(questionnaire)
  end

  def delete_questionnaire(questionnaire_id)
    Questionnaire.delete(questionnaire_id, where_in: { status: %w[editing closed] })
  end

  private

  def questionnaire_attributes(questionnaire)
    Questionnaire::COLUMNS.to_h do |column|
      [column.to_s, questionnaire.public_send(column)]
    end
  end
end
