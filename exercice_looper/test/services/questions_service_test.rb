require "minitest/autorun"
require "minitest/mock"

require_relative "../../services/questions_service"

class QuestionsServiceTest < Minitest::Test
  def run
    @database = Minitest::Mock.new
    PersistenceEngine.stub(:database, @database) { super }
  end

  def setup
    @service = QuestionsService.new
  end

  def teardown
    @database.verify
  end

  def test_create_question
    puts "######### TEST create_question #############"

    expect_question_insert("test bla bla", 1)

    result = @service.create_question("test bla bla", 42, 1)

    puts "Expected result: 10"
    puts "Actual result:   #{result}"

    assert_equal 10, result

    puts "Test IS GOOOODDDD"
  end

  def test_update_question_from_value_kind
    expect_question_type_lookup("Multi-line text", 2)
    expect_question_lookup
    @database.expect(:execute_write, { affected_rows: 1 }, [
      "UPDATE questions SET question_text = ?, question_type_id = ? WHERE question_id = ?",
      ["New label", 2, 10]
    ])

    result = @service.update_question_from_value_kind("10", "  New label  ", "42", "multi_line")

    assert_equal 1, result
  end

  def test_delete_question
    expect_question_lookup
    @database.expect(:execute_write, { affected_rows: 1 }, ["DELETE FROM questions WHERE question_id = ?", [10]])

    assert_equal 1, @service.delete_question("10", "42")
  end

  def test_update_rejects_a_question_from_another_questionnaire
    expect_question_lookup

    error = assert_raises(ArgumentError) do
      @service.update_question("10", "New label", "99", 2)
    end

    assert_equal "Question not found", error.message
  end

  def test_delete_rejects_a_question_from_another_questionnaire
    expect_question_lookup

    error = assert_raises(ArgumentError) do
      @service.delete_question("10", "99")
    end

    assert_equal "Question not found", error.message
  end

  def test_find_all_questions_by_questionnaire_id
    questions = [
      { "question_id" => 10, "question_text" => "First question", "questionnaire_id" => 42, "question_type_id" => 1 },
      { "question_id" => 11, "question_text" => "Second question", "questionnaire_id" => 42, "question_type_id" => 3 }
    ]
    question_types = [
      { "question_type_id" => 3, "description" => "Multi-line text" },
      { "question_type_id" => 1, "description" => "Single line text" }
    ]
    @database.expect(:execute, questions, ["SELECT * FROM questions WHERE questionnaire_id = ? ORDER BY question_id", [42]])
    @database.expect(:execute, question_types, ["SELECT * FROM question_types", []])

    expected = [
      {
        "question_id" => 10,
        "question_text" => "First question",
        "questionnaire_id" => 42,
        "question_type_id" => 1,
        "question_type_description" => "Single line text"
      },
      {
        "question_id" => 11,
        "question_text" => "Second question",
        "questionnaire_id" => 42,
        "question_type_id" => 3,
        "question_type_description" => "Multi-line text"
      }
    ]

    assert_equal expected, @service.find_all_questions_by_questionnaire_id(42)
  end

  def test_find_question_by_id_returns_a_hash_for_the_edit_view
    question = expect_question_lookup

    assert_equal question, @service.find_question_by_id("10")
  end

  def test_find_question_by_id_returns_nil_for_a_missing_question
    @database.expect(:execute, [], ["SELECT * FROM questions WHERE question_id = ?", ["10"]])

    assert_nil @service.find_question_by_id("10")
  end

  def test_create_question_from_value_kind
    puts "######### TEST create_question_from_value_kind #############"

    types = [
      ["single_line", "Single line text", 1],
      ["single_line_list", "List of single lines", 2],
      ["multi_line", "Multi-line text", 3]
    ]

    types.each do |value_kind, description, type_id|
      expect_question_type_lookup(description, type_id)

      expect_question_insert("test bla bla", type_id)

      result = @service.create_question_from_value_kind(
        "test bla bla", 42, value_kind
      )

      puts "Question type:   #{value_kind}"
      puts "Expected result: 10"
      puts "Actual result:   #{result}"

      assert_equal 10, result
    end

    puts "Test IS GOOOODDDD"
  end

  def test_create_question_from_value_kind_strips_spaces
    puts "######### TEST question label spaces #############"

    expect_question_type_lookup("Single line text", 1)

    expect_question_insert("What's Ruby?", 1)

    result = @service.create_question_from_value_kind(
      "  What's Ruby?  ", 42, "single_line"
    )

    assert_equal 10, result

    puts "Test IS GOOOODDDD"
  end

  def test_create_question_from_value_kind_with_empty_label
    puts "######### TEST empty question label #############"

    ["", "   ", nil].each do |label|
      error = assert_raises(ArgumentError) do
        @service.create_question_from_value_kind(label, 42, "single_line")
      end

      puts "Actual error: #{error.message}"

      assert_equal "Question label is required", error.message
    end

    puts "Test IS GOOOODDDD"
  end

  def test_create_question_from_value_kind_with_unknown_type
    puts "######### TEST unknown question type #############"

    error = assert_raises(ArgumentError) do
      @service.create_question_from_value_kind(
        "test bla bla", 42, "unknown_type"
      )
    end

    puts "Actual error: #{error.message}"

    assert_equal "Unknown question type", error.message

    puts "Test IS GOOOODDDD"
  end

  def test_create_question_from_value_kind_with_missing_database_type
    puts "######### TEST missing database question type #############"

    @database.expect(:execute, [], ["SELECT * FROM question_types WHERE description = ?", ["Single line text"]])

    error = assert_raises(ArgumentError) do
      @service.create_question_from_value_kind(
        "Your name?", 42, "single_line"
      )
    end

    puts "Actual error: #{error.message}"

    assert_equal(
      "Question type is missing from the database",
      error.message
    )
    puts "Test IS GOOOODDDD"
  end

  private

  def expect_question_lookup
    question = { "question_id" => 10, "question_text" => "Old label", "questionnaire_id" => 42, "question_type_id" => 1 }
    @database.expect(:execute, [question], ["SELECT * FROM questions WHERE question_id = ?", ["10"]])
    question
  end

  def expect_question_type_lookup(description, id)
    question_type = { "question_type_id" => id, "description" => description }
    @database.expect(:execute, [question_type], ["SELECT * FROM question_types WHERE description = ?", [description]])
  end

  def expect_question_insert(text, type_id)
    @database.expect(:execute_write, { last_id: 10 }, [
      "INSERT INTO questions (question_text, questionnaire_id, question_type_id) VALUES (?, ?, ?)",
      [text, 42, type_id]
    ])
  end
end
