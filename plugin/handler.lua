--- Adds a greeting to every response.
-- `require "soaig"` is the whole API of the gateway for a plugin.
local soaig = require "soaig"

local _M = { name = "hello", version = "0.1.0", priority = 500 }

--- Optional. Runs once, when the configuration is loaded. Do the costly work
-- here. Return nil and a message to refuse the configuration.
function _M.prepare(config)
  return { header_name = config.header_name, greeting = "Hello, " .. config.name }
end

--- Runs before the request goes upstream. Here a plugin may refuse it, with
-- `return soaig.response.error(403, "forbidden", "Not today.")`.
function _M.access(conf)
  local state = soaig.state("hello")
  local consumer = soaig.consumer.get()
  state.greeting = consumer and conf.greeting .. " from " .. consumer.name or conf.greeting
end

--- Runs when the response headers are known. It cannot wait for the network.
function _M.header_filter(conf)
  local greeting = soaig.state("hello").greeting
  -- Empty when another plugin ended the request before this one.
  if greeting then
    soaig.response.set_header(conf.header_name, greeting)
  end
end

return _M
