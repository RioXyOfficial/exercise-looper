require "minitest/autorun"
require "minitest/mock"

require_relative "../../services/questionnaires_service"

class QuestionnairesServiceTest < Minitest::Test
  def setup
    @questionnaire_repository = Minitest::Mock.new
    @database = Minitest::Mock.new
    @service = QuestionnairesService.new(@questionnaire_repository)
  end

  def teardown
    @database.verify
  end

  def test_create_questionnaire
    puts "######### TEST create_questionnaire #############"

    @database.expect(:execute_write, { last_id: 42 }, [
      "INSERT INTO questionnaires (title, status) VALUES (?, ?)",
      ["My questionnaire", "editing"]
    ])

    result = PersistenceEngine.stub(:database, @database) do
      @service.create_questionnaire("My questionnaire")
    end

    puts "Expected result: 42"
    puts "Actual result:   #{result}"

    assert_equal 42, result

    puts "Test IS GOOOODDDD"
  end

  def test_update_questionnaire
    puts "####### TEST update questionnaire #########"

    @questionnaire_repository.expect(:update, true, [42, "closed"])
    result = @service.update_questionnaire(42, "closed")

    puts "Expected result: true"
    puts "Actual result:   #{result}"

    assert_equal true, result
    @questionnaire_repository.verify

    puts "Test IS GOOOODDDD"
  end

  def test_fetch_all_questionnaires
    puts "######### TEST fetch_all_questionnaires #############"

    questionnaires = [
      { "id" => 42, "title" => "My questionnaire", "status" => "editing" },
      { "id" => 43, "title" => "Another questionnaire", "status" => "closed" }
    ]

    @questionnaire_repository.expect(:find_all, questionnaires, [])

    result = @service.fetch_all_questionnaires

    puts "Expected result: #{questionnaires}"
    puts "Actual result:   #{result}"

    assert_equal questionnaires, result
    @questionnaire_repository.verify

    puts "Test IS GOOOODDDD"
  end

  def test_fetch_questionnaire_by_questionnaire_id
    puts "######### TEST fetch_questionnaire_by_questionnaire_id #############"

    questionnaire = {
      "questionnaire_id" => 42,
      "title" => "My questionnaire",
      "status" => "editing"
    }

    @database.expect(:execute, [questionnaire], [
      "SELECT * FROM questionnaires WHERE questionnaire_id = ?", ["42"]
    ])
    result = PersistenceEngine.stub(:database, @database) do
      @service.fetch_questionnaire_by_questionnaire_id("42")
    end

    puts "Expected result: #{questionnaire}"
    puts "Actual result:   #{result}"

    assert_equal questionnaire, result

    puts "Test IS GOOOODDDD"
  end

  def test_fetch_questionnaire_by_questionnaire_id_returns_nil_when_missing
    @database.expect(:execute, [], ["SELECT * FROM questionnaires WHERE questionnaire_id = ?", ["42"]])

    PersistenceEngine.stub(:database, @database) do
      assert_nil @service.fetch_questionnaire_by_questionnaire_id("42")
    end
  end
end
