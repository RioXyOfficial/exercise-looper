require "minitest/autorun"
require "minitest/mock"

require_relative "../../services/questionnaires_service"

class QuestionnairesServiceTest < Minitest::Test
  def setup
    @database = Minitest::Mock.new
    @service = QuestionnairesService.new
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
    @database.expect(:execute_write, { affected_rows: 1 }, [
      "UPDATE questionnaires SET status = ? WHERE questionnaire_id = ?", ["closed", 42]
    ])

    PersistenceEngine.stub(:database, @database) do
      assert_equal 1, @service.update_questionnaire(42, "closed")
    end
  end

  def test_fetch_all_questionnaires
    questionnaires = [
      { "questionnaire_id" => 42, "title" => "My questionnaire", "status" => "editing" },
      { "questionnaire_id" => 43, "title" => "Another questionnaire", "status" => "closed" }
    ]

    @database.expect(:execute, questionnaires, ["SELECT * FROM questionnaires", []])
    @database.expect(:execute, [{ "questionnaire_id" => 42 }], [
      "SELECT DISTINCT questionnaire_id FROM questions", []
    ])

    expected = [questionnaires[0].merge("has_questions" => 1), questionnaires[1].merge("has_questions" => 0)]
    PersistenceEngine.stub(:database, @database) do
      assert_equal expected, @service.fetch_all_questionnaires
    end
  end

  def test_fetch_all_questionnaires_when_empty
    @database.expect(:execute, [], ["SELECT * FROM questionnaires", []])

    PersistenceEngine.stub(:database, @database) do
      assert_empty @service.fetch_all_questionnaires
    end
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

  def test_delete_questionnaire_limits_the_delete_to_allowed_statuses
    @database.expect(:execute_write, { affected_rows: 1 }, [
      "DELETE FROM questionnaires WHERE questionnaire_id = ? AND status IN (?, ?)",
      ["42", "editing", "closed"]
    ])

    PersistenceEngine.stub(:database, @database) do
      assert_equal 1, @service.delete_questionnaire("42")
    end
  end
end
