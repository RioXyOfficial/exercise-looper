# frozen_string_literal: true

class QueryBuilder
  def self.insert(table, attributes)
    columns = attributes.keys.join(", ")
    placeholders = Array.new(attributes.size, "?").join(", ")

    sql = "INSERT INTO #{table} (#{columns}) VALUES (#{placeholders})"
    [sql, attributes.values]
  end

  def self.select(table, where: {}, order_by: nil)
    sql = "SELECT * FROM #{validate_identifier(table)}"
    parameters = []

    unless where.empty?
      conditions = where.keys.map do |column|
        "#{validate_identifier(column)} = ?"
      end

      sql += " WHERE #{conditions.join(' AND ')}"
      parameters = where.values
    end

    unless order_by.nil?
      sql += " ORDER BY #{validate_identifier(order_by)}"
    end

    [sql, parameters]
  end

  def self.select_distinct(table, column)
    ["SELECT DISTINCT #{validate_identifier(column)} FROM #{validate_identifier(table)}", []]
  end

  def self.update(table, attributes, primary_key, id)
    raise ArgumentError, "Update requires at least one attribute" if attributes.empty?

    assignments = attributes.keys.map do |column|
      "#{validate_identifier(column)} = ?"
    end

    sql = "UPDATE #{validate_identifier(table)} SET #{assignments.join(', ')}"
    sql += " WHERE #{validate_identifier(primary_key)} = ?"
    [sql, attributes.values + [id]]
  end

  def self.delete(table, primary_key, id, where_in: {})
    sql = "DELETE FROM #{validate_identifier(table)} WHERE #{validate_identifier(primary_key)} = ?"
    parameters = [id]

    where_in.each do |column, values|
      identifier = validate_identifier(column)
      if values.empty?
        sql += " AND 1 = 0"
      else
        placeholders = Array.new(values.size, "?").join(", ")
        sql += " AND #{identifier} IN (#{placeholders})"
        parameters.concat(values)
      end
    end

    [sql, parameters]
  end

  def self.validate_identifier(identifier)
    unless identifier.to_s.match?(/\A[a-zA-Z_][a-zA-Z0-9_]*\z/)
      raise ArgumentError, "Invalid SQL identifier: #{identifier}"
    end

    identifier.to_s
  end

  private_class_method :validate_identifier
end
