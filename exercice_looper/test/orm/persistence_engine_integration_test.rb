# frozen_string_literal: true

require "minitest/autorun"
require_relative "../../db/database"
require_relative "../../orm/persistence_engine"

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