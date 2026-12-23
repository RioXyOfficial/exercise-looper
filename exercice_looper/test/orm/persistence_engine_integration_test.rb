# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../db/database"
require_relative "../../orm/persistence_engine"
require_relative "../../models/question"

class OrmReadTestEntity
  TABLE_NAME = "orm_read_test"
  PRIMARY_KEY = :id
  COLUMNS = [:id, :title].freeze

  attr_reader :id, :title

  def initialize(id:, title:)
    @id = id
    @title = title
  end
end

class PersistenceEngineIntegrationTest < Minitest::Test
  def setup
    Database.execute(<<~SQL)
      CREATE TEMPORARY TABLE orm_read_test (
        id INT AUTO_INCREMENT PRIMARY KEY,
        title VARCHAR(255) NOT NULL
      ) ENGINE=InnoDB
    SQL

    Database.execute_write(
      "INSERT INTO orm_read_test (title) VALUES (?)",
      ["Mathematics"]
    )

    Database.execute_write(
      "INSERT INTO orm_read_test (title) VALUES (?)",
      ["History"]
    )
  end

  def teardown
    Database.execute("DROP TEMPORARY TABLE IF EXISTS orm_read_test")
  end

  def test_all_returns_hydrated_objects
    objects = PersistenceEngine.all(OrmReadTestEntity, order_by: :id)

    assert_equal 2, objects.size
    assert_instance_of OrmReadTestEntity, objects.first
    assert_equal "Mathematics", objects.first.title
    assert_equal "History", objects.last.title
  end

  def test_find_returns_matching_object
    object = PersistenceEngine.find(OrmReadTestEntity, 1)

    assert_instance_of OrmReadTestEntity, object
    assert_equal 1, object.id
    assert_equal "Mathematics", object.title
  end

  def test_find_returns_nil_when_not_found
    assert_nil PersistenceEngine.find(OrmReadTestEntity, 999)
  end

  def test_where_filters_results
    objects = PersistenceEngine.where(
      OrmReadTestEntity,
      title: "History"
    )

    assert_equal 1, objects.size
    assert_equal "History", objects.first.title
  end

  def test_where_returns_empty_array
    objects = PersistenceEngine.where(
      OrmReadTestEntity,
      title: "Unknown"
    )

    assert_empty objects
  end
end

class QuestionPersistenceIntegrationTest < Minitest::Test
  def test_insert_update_and_delete_a_question
    Database.execute(<<~SQL)
      CREATE TEMPORARY TABLE questions (
        question_id INT AUTO_INCREMENT PRIMARY KEY,
        question_text VARCHAR(255) NOT NULL,
        questionnaire_id INT NOT NULL,
        question_type_id INT NOT NULL
      ) ENGINE=InnoDB
    SQL
    table_created = true

    question = Question.new(question_text: "Original question", questionnaire_id: 42, question_type_id: 1)
    id = PersistenceEngine.insert(question)
    assert_operator id, :>, 0
    assert_equal id, question.question_id

    text = "What's Ruby?"
    assert_equal 1, PersistenceEngine.update(Question, id, { question_text: text, question_type_id: 2 })
    updated_question = PersistenceEngine.find(Question, id)
    assert_equal text, updated_question.question_text
    assert_equal 2, updated_question.question_type_id
    assert_equal 42, updated_question.questionnaire_id

    assert_equal 1, PersistenceEngine.delete(Question, id)
    assert_nil PersistenceEngine.find(Question, id)
  ensure
    Database.execute("DROP TEMPORARY TABLE IF EXISTS questions") if table_created
  end
end
