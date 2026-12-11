# frozen_string_literal: true

require_relative "../db/database"
require_relative "query_builder"

class PersistenceEngine
  def insert(entity)
    model = entity.class
    primary_key = model::PRIMARY_KEY
    unless entity.public_send(primary_key).nil?
      raise ArgumentError, "Cannot insert an entity that already has a primary key"
    end

    attributes = {}
    model::COLUMNS.each do |column|
      next if column == primary_key

      attributes[column] = entity.public_send(column)
    end

    sql, params = QueryBuilder.insert(model::TABLE_NAME, attributes)
    result = Database.execute_write(sql, params)

    id = result.fetch(:last_id)
    entity.public_send("#{primary_key}=", id)
    id
  end
end
