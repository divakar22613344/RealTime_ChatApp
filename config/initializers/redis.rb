require 'redis'
# require 'connection_pool'
require 'pond'

$redis_pond = Pond.new(:maximum_size => 5, :timeout => 0.5) { Redis.new }