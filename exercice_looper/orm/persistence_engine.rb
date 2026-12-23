# frozen_string_literal: true

require_relative "query_builder"

class PersistenceEngine
  def self.insert(entity)
    model = entity.class
    primary_key = model::PRIMARY_KEY
    unless entity.public_send(primary_key).nil?
      raise ArgumentError, "Cannot insert an entity that already has a primary key"
    end

    attributes = {}
    columns = if model.const_defined?(:INSERT_COLUMNS, false)
            model::INSERT_COLUMNS
          else
            model::COLUMNS
          end
    columns.each do |column|
      next if column == primary_key

      attributes[column] = entity.public_send(column)
    end

    sql, parameters = QueryBuilder.insert(model::TABLE_NAME, attributes)
    id = database.execute_write(sql, parameters).fetch(:last_id)
    entity.public_send("#{primary_key}=", id)
    id
  end

  def self.update(model, id, attributes)
    sql, parameters = QueryBuilder.update(model::TABLE_NAME, attributes, model::PRIMARY_KEY, id)
    database.execute_write(sql, parameters).fetch(:affected_rows)
  end

  def self.delete(model, id, where_in: {})
    sql, parameters = QueryBuilder.delete(model::TABLE_NAME, model::PRIMARY_KEY, id, where_in: where_in)
    database.execute_write(sql, parameters).fetch(:affected_rows)
  end

  def self.all(model, order_by: nil)
    where(model, order_by: order_by)
  end

  def self.distinct_values(model, column)
    sql, parameters = QueryBuilder.select_distinct(model::TABLE_NAME, column)
    database.execute(sql, parameters).map { |row| row.fetch(column.to_s) }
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
