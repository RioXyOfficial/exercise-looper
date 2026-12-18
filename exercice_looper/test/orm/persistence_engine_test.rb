# frozen_string_literal: true

require "minitest/autorun"
require "minitest/mock"
require_relative "../../orm/persistence_engine"
require_relative "../../models/questionnaire"
require_relative "../../models/question"
require_relative "../../models/question_type"

class PersistenceEngineTest < Minitest::Test

  def setup
    @database = Minitest::Mock.new
  end

  def test_all_returns_model_objects
    rows = [
      { "questionnaire_id" => 1, "title" => "Math", "status" => "editing" },
      { "questionnaire_id" => 2, "title" => "History", "status" => "editing" }
    ]

    @database.expect(:execute, rows, [
      "SELECT * FROM questionnaires", []
    ])

    PersistenceEngine.stub(:database, @database) do
      questionnaires = PersistenceEngine.all(Questionnaire)

      assert_equal 2, questionnaires.size
      assert_instance_of Questionnaire, questionnaires.first
      assert_equal "Math", questionnaires.first.title
      assert_equal "History", questionnaires.last.title
    end

    @database.verify
  end

  def test_find_returns_object_by_primary_key
    rows = [
      { "questionnaire_id" => 1, "title" => "Math", "status" => "editing" }
    ]

    @database.expect(:execute, rows, [
      "SELECT * FROM questionnaires WHERE questionnaire_id = ?", [1]
    ])

    PersistenceEngine.stub(:database, @database) do
      questionnaire = PersistenceEngine.find(Questionnaire, 1)

      assert_instance_of Questionnaire, questionnaire
      assert_equal 1, questionnaire.questionnaire_id
      assert_equal "Math", questionnaire.title
    end

    @database.verify
  end

  def test_find_returns_nil_when_not_found
    @database.expect(:execute, [], [
      "SELECT * FROM questionnaires WHERE questionnaire_id = ?", [999]
    ])

    PersistenceEngine.stub(:database, @database) do
      assert_nil PersistenceEngine.find(Questionnaire, 999)
    end

    @database.verify
  end

  def test_where_returns_filtered_objects
    rows = [
      {
        "question_id" => 3,
        "question_text" => "What is 2 + 2?",
        "questionnaire_id" => 1,
        "question_type_id" => 2
      }
    ]

    @database.expect(:execute, rows, [
      "SELECT * FROM questions WHERE questionnaire_id = ?", [1]
    ])

    PersistenceEngine.stub(:database, @database) do
      questions = PersistenceEngine.where(Question, questionnaire_id: 1)

      assert_equal 1, questions.size
      assert_instance_of Question, questions.first
      assert_equal "What is 2 + 2?", questions.first.question_text
      assert_equal 1, questions.first.questionnaire_id
    end

    @database.verify
  end

  def test_where_returns_empty_array_when_no_results
    @database.expect(:execute, [], [
      "SELECT * FROM questions WHERE questionnaire_id = ?", [999]
    ])

    PersistenceEngine.stub(:database, @database) do
      assert_empty PersistenceEngine.where(Question, questionnaire_id: 999)
    end

    @database.verify
  end

  def test_all_with_order_by
    @database.expect(:execute, [], [
      "SELECT * FROM questions ORDER BY question_id", []
    ])

    PersistenceEngine.stub(:database, @database) do
      assert_empty PersistenceEngine.all(Question, order_by: :question_id)
    end

    @database.verify
  end

  def test_hydration_with_symbol_keys_and_extra_columns
    rows = [
      {
        question_type_id: 1,
        description: "Text",
        extra_column: "ignored"
      }
    ]

    @database.expect(:execute, rows, [
      "SELECT * FROM question_types", []
    ])

    PersistenceEngine.stub(:database, @database) do
      types = PersistenceEngine.all(QuestionType)

      assert_instance_of QuestionType, types.first
      assert_equal 1, types.first.question_type_id
      assert_equal "Text", types.first.description
    end

    @database.verify
  end
end