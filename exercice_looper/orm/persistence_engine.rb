# frozen_string_literal: true

require_relative "query_builder"

class PersistenceEngine
  def self.all(model, order_by: nil)
    where(model, order_by: order_by)
  end

  def self.find(model, id)
    where(model, model::PRIMARY_KEY => id).first
  end

  def self.where(model, conditions = {}, order_by: nil, **filters)
    conditions = conditions.merge(filters)

    sql, parameters = QueryBuilder.select(
      model::TABLE_NAME,
      where: conditions,
      order_by: order_by
    )

    rows = database.execute(sql, parameters)

    rows.map do |row|
      hydrate(model, row)
    end
  end

  def self.hydrate(model, row)
    attributes = row.transform_keys(&:to_sym)

    attributes = attributes.select do |column, _value|
      model::COLUMNS.include?(column)
    end

    model.new(**attributes)
  end

  def self.database
    require_relative "../db/database"
    Database
  end

  private_class_method :hydrate, :database
end
