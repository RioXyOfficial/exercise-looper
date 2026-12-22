# frozen_string_literal: true

require "dotenv"
require "rack"
require "rack/static"

require_relative "db/database"
require_relative "app"

Dotenv.load(File.expand_path(".env", __dir__))

Database.connection

use Rack::MethodOverride
use Rack::Static,
    urls: ["/assets"],
    root: File.expand_path("..", __dir__)


run App.new
