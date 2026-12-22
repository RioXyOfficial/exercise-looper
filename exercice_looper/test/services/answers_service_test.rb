require "minitest/autorun"
require_relative "../../services/answers_service"

class AnswersServiceTest < Minitest::Test
  def setup
    @service = AnswersService.new
    @questions = [{ "question_id" => 1 }, { "question_id" => 2 }]

    Database.execute(<<~SQL)
      CREATE TEMPORARY TABLE questionnaires (
        questionnaire_id INT PRIMARY KEY,
        title VARCHAR(255),
        status VARCHAR(20)
      ) ENGINE=InnoDB
    SQL

    Database.execute(<<~SQL)
      CREATE TEMPORARY TABLE questions (
        question_id INT PRIMARY KEY,
        question_text VARCHAR(255),
        questionnaire_id INT,
        question_type_id INT
      ) ENGINE=InnoDB
    SQL

    Database.execute(<<~SQL)
      CREATE TEMPORARY TABLE answers (
        answer_id INT AUTO_INCREMENT PRIMARY KEY,
        submission_id INT,
        question_id INT NOT NULL,
        answer_text TEXT,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        UNIQUE (submission_id, question_id),
        CHECK (answer_text <> '__FAIL__')
      ) ENGINE=InnoDB
    SQL

    Database.execute("INSERT INTO questionnaires VALUES (1, 'Test', 'answering')")
    Database.execute("INSERT INTO questions VALUES (3, 'C', 1, 1), (1, 'A', 1, 1), (2, 'B', 1, 1)")
  end

  def teardown
    Database.execute("DROP TEMPORARY TABLE IF EXISTS answers")
    Database.execute("DROP TEMPORARY TABLE IF EXISTS questions")
    Database.execute("DROP TEMPORARY TABLE IF EXISTS questionnaires")
  end

  def test_questions_without_answers
    Answer.create(question_id: 1, submission_id: 10, answer_text: "Bonjour")
    results = @service.find_answers_by_questionnaire_id(1)

    assert_equal [1, 2, 3], results[:questions].map { |q| q[:id] }
  end

  def test_separate_submissions
    Answer.create(question_id: 1, submission_id: 10, answer_text: "Lucas")
    Answer.create(question_id: 1, submission_id: 20, answer_text: "Pedro")

    results = @service.find_answers_by_questionnaire_id(1)

    assert_equal 2, results[:attempts].size
    assert_equal "Lucas", results[:attempts][0][:answers][1]
    assert_equal "Pedro", results[:attempts][1][:answers][1]
  end

  def test_create_and_update_submission
    id = @service.create_submission(@questions, {"1" => "A", "2" => "B"})

    assert_equal ["A", "B"], Answer.where(submission_id: id, order_by: :question_id).map(&:answer_text)

    @service.update_submission(id, @questions, {"1" => "C", "2" => "D"})

    assert_equal ["C", "D"], Answer.where(submission_id: id, order_by: :question_id).map(&:answer_text)
  end

  def test_create_rollback
    assert_raises(Mysql2::Error) do
      @service.create_submission(@questions, {"1" => "A", "2" => "__FAIL__"})
    end

    assert_empty Answer.all
  end

  def test_update_rollback
    id = @service.create_submission(@questions, {"1" => "A", "2" => "B"})

    assert_raises(Mysql2::Error) do
      @service.update_submission(id, @questions, {"1" => "C", "2" => "__FAIL__"})
    end

    assert_equal ["A", "B"], Answer.where(submission_id: id, order_by: :question_id).map(&:answer_text)
  end
end