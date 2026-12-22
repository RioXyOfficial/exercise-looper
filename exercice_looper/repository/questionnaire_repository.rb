# frozen_string_literal: true

require_relative "../db/database"

class QuestionnaireRepository
  def initialize(db_connection = Database.connection)
    @db = db_connection
  end

  def find_all
    @db.query(
      "SELECT questionnaires.*,
      EXISTS(
        SELECT 1
        FROM questions
        WHERE questions.questionnaire_id = questionnaires.questionnaire_id
      ) AS has_questions
      FROM questionnaires"
    ).to_a
  end

  def update(questionnaire_id, status)
    statement = @db.prepare("UPDATE questionnaires SET status = ? WHERE questionnaire_id = ?")
    statement.execute(status, questionnaire_id)
  end

  def delete(questionnaire_id)
    statement = @db.prepare("DELETE FROM questionnaires WHERE questionnaire_id = ? AND status IN ('editing', 'closed')")
    statement.execute(questionnaire_id)
  end
end
