require "minitest/autorun"
require "minitest/mock"

require_relative "../../services/questions_service"

class QuestionsServiceTest < Minitest::Test
  def setup
    @questions_repository = Minitest::Mock.new
    @persistence_engine = Minitest::Mock.new
    @service = QuestionsService.new(@questions_repository, @persistence_engine)
  end

  def teardown
    @persistence_engine.verify
  end

  def test_create_question
    puts "######### TEST create_question #############"

    expect_question_insert("test bla bla", 1)

    result = @service.create_question("test bla bla", 42, 1)

    puts "Expected result: 10"
    puts "Actual result:   #{result}"

    assert_equal 10, result
    @persistence_engine.verify

    puts "Test IS GOOOODDDD"
  end

  def test_update_question_from_value_kind
    question = Question.new(question_id: 10, question_text: "Old label", questionnaire_id: 42, question_type_id: 1)
    @questions_repository.expect(:find_question_type_id_by_description, 2, ["Multi-line text"])
    @persistence_engine.expect(:find, question, [Question, "10"])
    attributes = { question_text: "New label", question_type_id: 2 }
    @persistence_engine.expect(:update, 1, [Question, 10, attributes])

    result = @service.update_question_from_value_kind("10", "  New label  ", "42", "multi_line")

    assert_equal 1, result
    @questions_repository.verify
  end

  def test_delete_question
    question = Question.new(question_id: 10, question_text: "Old label", questionnaire_id: 42, question_type_id: 1)
    @persistence_engine.expect(:find, question, [Question, "10"])
    @persistence_engine.expect(:delete, 1, [Question, 10])

    assert_equal 1, @service.delete_question("10", "42")
  end

  def test_update_rejects_a_question_from_another_questionnaire
    question = Question.new(question_id: 10, question_text: "Old label", questionnaire_id: 42, question_type_id: 1)
    @persistence_engine.expect(:find, question, [Question, "10"])

    error = assert_raises(ArgumentError) do
      @service.update_question("10", "New label", "99", 2)
    end

    assert_equal "Question not found", error.message
  end

  def test_delete_rejects_a_question_from_another_questionnaire
    question = Question.new(question_id: 10, question_text: "Old label", questionnaire_id: 42, question_type_id: 1)
    @persistence_engine.expect(:find, question, [Question, "10"])

    error = assert_raises(ArgumentError) do
      @service.delete_question("10", "99")
    end

    assert_equal "Question not found", error.message
  end

  def test_find_all_questions_by_questionnaire_id
    puts "######### TEST find_all_questions_by_questionnaire_id #############"

    questions = [
      {
        "question_id" => 10,
        "question_text" => "test bla bla",
        "questionnaire_id" => 42,
        "question_type_id" => 1
      },
      {
        "question_id" => 11,
        "question_text" => "test bla bla",
        "questionnaire_id" => 42,
        "question_type_id" => 3
      }
    ]

    @questions_repository.expect(
      :find_all_questions_by_questionnaire_id, questions, [42]
    )

    result = @service.find_all_questions_by_questionnaire_id(42)

    puts "Expected result: #{questions}"
    puts "Actual result:   #{result}"

    assert_equal questions, result
    @questions_repository.verify

    puts "Test IS GOOOODDDD"
  end

  def test_create_question_from_value_kind
    puts "######### TEST create_question_from_value_kind #############"

    types = [
      ["single_line", "Single line text", 1],
      ["single_line_list", "List of single lines", 2],
      ["multi_line", "Multi-line text", 3]
    ]

    types.each do |value_kind, description, type_id|
      @questions_repository.expect(
        :find_question_type_id_by_description, type_id, [description]
      )

      expect_question_insert("test bla bla", type_id)

      result = @service.create_question_from_value_kind(
        "test bla bla", 42, value_kind
      )

      puts "Question type:   #{value_kind}"
      puts "Expected result: 10"
      puts "Actual result:   #{result}"

      assert_equal 10, result
    end

    @questions_repository.verify
    @persistence_engine.verify

    puts "Test IS GOOOODDDD"
  end

  def test_create_question_from_value_kind_strips_spaces
    puts "######### TEST question label spaces #############"

    @questions_repository.expect(
      :find_question_type_id_by_description, 1, ["Single line text"]
    )

    expect_question_insert("What's Ruby?", 1)

    result = @service.create_question_from_value_kind(
      "  What's Ruby?  ", 42, "single_line"
    )

    assert_equal 10, result
    @questions_repository.verify
    @persistence_engine.verify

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

    @questions_repository.verify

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
    @questions_repository.verify

    puts "Test IS GOOOODDDD"
  end

  def test_create_question_from_value_kind_with_missing_database_type
    puts "######### TEST missing database question type #############"

    @questions_repository.expect(
      :find_question_type_id_by_description, nil, ["Single line text"]
    )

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
    @questions_repository.verify
    puts "Test IS GOOOODDDD"
  end

  private

  def expect_question_insert(text, type_id)
    @persistence_engine.expect(:insert, 10) do |question|
      assert_instance_of Question, question
      assert_nil question.question_id
      assert_equal text, question.question_text
      assert_equal 42, question.questionnaire_id
      assert_equal type_id, question.question_type_id
      true
    end
  end
end
