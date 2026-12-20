# frozen_string_literal: true

require_relative "../models/question"
require_relative "../orm/persistence_engine"

class QuestionsService
  QUESTION_TYPE_DESCRIPTIONS = {
    "single_line" => "Single line text",
    "single_line_list" => "List of single lines",
    "multi_line" => "Multi-line text",
  }.freeze

  def initialize(questions_repository, persistence_engine = PersistenceEngine)
    @questions_repository = questions_repository
    @persistence_engine = persistence_engine
  end

  def create_question(question_text, questionnaire_id, question_type_id)
    question = Question.new(
      question_text: question_text,
      questionnaire_id: questionnaire_id,
      question_type_id: question_type_id
    )
    question_id = @persistence_engine.insert(question)
    puts "[ORM] Created question id=#{question_id}"
    question_id
  end


  def update_question_from_value_kind(question_id, question_text, questionnaire_id, value_kind)
    question_text = question_text.to_s.strip

    if question_text.empty?
      raise ArgumentError, "Question label is required"
    end

    description = QUESTION_TYPE_DESCRIPTIONS[value_kind]

    if description.nil?
      raise ArgumentError, "Unknown question type"
    end

    question_type_id = @questions_repository.find_question_type_id_by_description(description)

    if question_type_id.nil?
      raise ArgumentError, "Question type is NOT ON the DB"
    end

    update_question(question_id, question_text, questionnaire_id, question_type_id)
  end


  def create_question_from_value_kind(question_text, questionnaire_id, value_kind)
    question_text = question_text.to_s.strip

    if question_text.empty?
      raise ArgumentError, "Question label is required"
    end

    description = QUESTION_TYPE_DESCRIPTIONS[value_kind]

    if description.nil?
      raise ArgumentError, "Unknown question type"
    end

    question_type_id = @questions_repository.find_question_type_id_by_description(description)

    if question_type_id.nil?
      raise ArgumentError, "Question type is missing from the database"
    end

    create_question(question_text, questionnaire_id, question_type_id)
  end

  def update_question(question_id, question_text, questionnaire_id, question_type_id)
    question = question_in_questionnaire(question_id, questionnaire_id)
    @persistence_engine.update(Question, question.question_id, {
      question_text: question_text,
      question_type_id: question_type_id
    })
  end

  def delete_question(question_id, questionnaire_id)
    question = question_in_questionnaire(question_id, questionnaire_id)
    @persistence_engine.delete(Question, question.question_id)
  end

  def find_all_questions_by_questionnaire_id(questionnaire_id)
    @questions_repository.find_all_questions_by_questionnaire_id(questionnaire_id)
  end

  def find_question_by_id(question_id)
    @questions_repository.find_question_by_id(question_id)
  end

  private

  def question_in_questionnaire(question_id, questionnaire_id)
    question = @persistence_engine.find(Question, question_id)
    if question.nil? || question.questionnaire_id.to_s != questionnaire_id.to_s
      raise ArgumentError, "Question not found"
    end

    question
  end
end
