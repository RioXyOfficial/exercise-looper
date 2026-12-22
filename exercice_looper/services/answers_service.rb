require_relative "../models/answer"
require_relative "../models/question"
require_relative "../models/questionnaire"
require_relative "../db/database"

class AnswersService

  def create_submission(questions, answers)
    raise ArgumentError, "Questionnaire has no questions" if questions.empty?
    raise ArgumentError, "Invalid answers" unless answers.is_a?(Hash)

    Database.transaction do
      submission_id = nil

      questions.each do |question|
        question_id = question["question_id"]
        answer = Answer.create(submission_id: submission_id, question_id: question_id, answer_text: answers[question_id.to_s].to_s)

        if submission_id.nil?
          submission_id = answer.answer_id
          Answer.update(answer.answer_id, { submission_id: submission_id })
        end
      end

      submission_id
    end
  end

  def find_answers(questionnaire_id, submission_id)
    questions = Question.where(questionnaire_id: questionnaire_id)
    question_ids = questions.map(&:question_id)
    answers = Answer.where(submission_id: submission_id, order_by: :question_id)

    answers.select { |answer| question_ids.include?(answer.question_id) }.map do |answer|
      { "question_id" => answer.question_id, "answer_text" => answer.answer_text }
    end
  end

  def find_answers_by_questionnaire_id(questionnaire_id)
    questionnaire = Questionnaire.find(questionnaire_id)
    return nil unless questionnaire

    questions = Question.where(questionnaire_id: questionnaire_id, order_by: :question_id)
    attempts = {}

    questions.each do |question|
      Answer.where(question_id: question.question_id).each do |answer|
        next if answer.submission_id.nil?

        attempt = attempts[answer.submission_id] ||= { id: answer.submission_id, created_at: nil, answers: {} }

        attempt[:answers][question.question_id] = answer.answer_text
        attempt[:created_at] = [attempt[:created_at], answer.created_at].compact.min
      end
    end

    question_list = questions.map {|q| { id: q.question_id, text: q.question_text }}
    {title: questionnaire.title, questions: question_list, attempts: attempts.values.sort_by { |a| a[:id] }}
  end

  def update_submission(submission_id, questions, answers)
    raise ArgumentError, "Invalid answers" unless answers.is_a?(Hash)

    Database.transaction do
      questions.each do |question|
        question_id = question["question_id"]
        answer = Answer.where(submission_id: submission_id, question_id: question_id).first

        next unless answer

        Answer.update(answer.answer_id, {answer_text: answers[question_id.to_s].to_s})
      end
    end
  end
end