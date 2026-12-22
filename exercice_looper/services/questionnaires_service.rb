# frozen_string_literal: true

require_relative "../repository/questionnaire_repository"
require_relative "../models/questionnaire"

class QuestionnairesService
  def initialize(questionnaire_repository = QuestionnaireRepository.new)
    @questionnaire_repository = questionnaire_repository
  end

  def create_questionnaire(title)
    Questionnaire.create(title: title).questionnaire_id
  end

  def update_questionnaire(questionnaire_id, status)
    @questionnaire_repository.update(questionnaire_id, status)
  end

  def fetch_all_questionnaires
    @questionnaire_repository.find_all
  end

  def fetch_questionnaire_by_questionnaire_id(questionnaire_id)
    questionnaire = Questionnaire.find(questionnaire_id)
    return unless questionnaire

    Questionnaire::COLUMNS.to_h do |column|
      [column.to_s, questionnaire.public_send(column)]
    end
  end

  def delete_questionnaire(questionnaire_id)
    @questionnaire_repository.delete(questionnaire_id)
  end
end
