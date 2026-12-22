# frozen_string_literal: true

require_relative "../orm/persistence_engine"

class BaseModel
  def self.create(**attributes)
    entity = new(**attributes)
    PersistenceEngine.insert(entity)
    entity
  end

  def self.find(id)
    PersistenceEngine.find(self, id)
  end

  def self.all(order_by: nil)
    PersistenceEngine.all(self, order_by: order_by)
  end

  def self.distinct_values(column)
    PersistenceEngine.distinct_values(self, column)
  end

  def self.where(conditions = {}, **options)
    PersistenceEngine.where(self, conditions, **options)
  end

  def self.update(id, attributes)
    PersistenceEngine.update(self, id, attributes)
  end

  def self.delete(id, where_in: {})
    PersistenceEngine.delete(self, id, where_in: where_in)
  end
end
