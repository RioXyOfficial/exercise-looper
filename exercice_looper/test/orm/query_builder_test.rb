# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../orm/query_builder"
class QueryBuilderTest < Minitest::Test
  def test_insert_builds_sql_and_parameters
    attributes = {
      question_text: "Hello MY bruda",
      questionnaire_id: 1,
      question_type_id: 2
    }

    expected = ["INSERT INTO questions (question_text, questionnaire_id, question_type_id) VALUES (?, ?, ?)", ["Hello MY bruda", 1, 2]]

    actual = QueryBuilder.insert("questions", attributes)

    puts "Expected  #{expected.inspect}"
    puts "Actual    #{actual.inspect}"

    assert_equal expected, actual
  end


  def test_select_without_conditions
    expected = ["SELECT * FROM questions", []]

    assert_equal expected, QueryBuilder.select("questions")
  end

  def test_select_with_one_condition
    expected = ["SELECT * FROM questions WHERE questionnaire_id = ?", [1]]

    assert_equal expected, QueryBuilder.select("questions", where: { questionnaire_id: 1 })
  end

  def test_select_with_multiple_conditions
    expected = ["SELECT * FROM questions WHERE questionnaire_id = ? AND question_type_id = ?", [1, 2]]

    actual = QueryBuilder.select("questions", where: {
      questionnaire_id: 1,
      question_type_id: 2
    })

    assert_equal expected, actual
  end

  def test_select_with_order_by
    expected = ["SELECT * FROM questions WHERE questionnaire_id = ? ORDER BY question_id", [1]]

    actual = QueryBuilder.select("questions", where: { questionnaire_id: 1 }, order_by: :question_id)

    assert_equal expected, actual
  end


  def test_select_with_empty_conditions
    expected = ["SELECT * FROM questions", []]

    assert_equal expected, QueryBuilder.select("questions", where: {})
  end

  def test_select_rejects_invalid_table_name
    assert_raises(ArgumentError) do
      QueryBuilder.select("questions; DROP TABLE questions")
    end
  end

  def test_select_rejects_invalid_column_name
    assert_raises(ArgumentError) do
      QueryBuilder.select("questions", where: { "id OR 1=1" => 1 })
    end
  end

  def test_select_rejects_invalid_order_by
    assert_raises(ArgumentError) do
      QueryBuilder.select("questions", order_by: "id; DROP TABLE questions")
    end
  end
end