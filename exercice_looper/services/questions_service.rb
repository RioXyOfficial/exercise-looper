# frozen_string_literal: true

require_relative "../models/question"
require_relative "../models/question_type"

class QuestionsService
  QUESTION_TYPE_DESCRIPTIONS = {
    "single_line" => "Single line text",
    "single_line_list" => "List of single lines",
    "multi_line" => "Multi-line text",
  }.freeze

  def create_question(question_text, questionnaire_id, question_type_id)
    question = Question.create(
      question_text: question_text,
      questionnaire_id: questionnaire_id,
      question_type_id: question_type_id
    )
    question_id = question.question_id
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

    question_type_id = QuestionType.where(description: description).first&.question_type_id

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

    question_type_id = QuestionType.where(description: description).first&.question_type_id

    if question_type_id.nil?
      raise ArgumentError, "Question type is missing from the database"
    end

    create_question(question_text, questionnaire_id, question_type_id)
  end

  def update_question(question_id, question_text, questionnaire_id, question_type_id)
    question = question_in_questionnaire(question_id, questionnaire_id)
    Question.update(question.question_id, {
      question_text: question_text,
      question_type_id: question_type_id
    })
  end

  def delete_question(question_id, questionnaire_id)
    question = question_in_questionnaire(question_id, questionnaire_id)
    Question.delete(question.question_id)
  end

  def find_all_questions_by_questionnaire_id(questionnaire_id)
    questions = Question.where(questionnaire_id: questionnaire_id, order_by: :question_id)
    return [] if questions.empty?

    question_types = QuestionType.all.to_h do |question_type|
      [question_type.question_type_id, question_type]
    end

    questions.filter_map do |question|
      question_type = question_types[question.question_type_id]
      next unless question_type

      {
        "question_id" => question.question_id,
        "question_text" => question.question_text,
        "questionnaire_id" => question.questionnaire_id,
        "question_type_id" => question.question_type_id,
        "question_type_description" => question_type.description
      }
    end
  end

  def find_question_by_id(question_id)
    question = Question.find(question_id)
    return unless question

    Question::COLUMNS.to_h do |column|
      [column.to_s, question.public_send(column)]
    end
  end

  private

  def question_in_questionnaire(question_id, questionnaire_id)
    question = Question.find(question_id)
    if question.nil? || question.questionnaire_id.to_s != questionnaire_id.to_s
      raise ArgumentError, "Question not found"
    end

    question
  end
end
