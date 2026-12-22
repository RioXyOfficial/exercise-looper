require "rack"

require_relative "router/router"

class App
  def initialize
    @router = Router.new
  end

  def call(env)
    request = Rack::Request.new(env)
    @router.dispatch(request)
  end
end
