# frozen_string_literal: true

class QueryBuilder
  def self.insert(table, attributes)
    puts "[QueryBuilder] INSERT table=#{table.inspect} attributes=#{attributes}"
    columns = attributes.keys.join(", ")
    placeholders = Array.new(attributes.size, "?").join(", ")

    sql = "INSERT INTO #{table} (#{columns}) VALUES (#{placeholders})"
    [sql, attributes.values]
  end

  def self.select(table, attributes)
    puts "[QueryBuilder] SELECT table=#{table.inspect} attributes=#{attributes}"
    columns = attributes.key.join(", ")
    placeholders = Array.new(attributes.size, "?").join(", ")

    sql = "SELECT #{columns} FROM #{table} WHERE #{placeholders}"
    [sql, attributes.values]
  end
end
