local main = {}

_G.widgets = require("services.widgets")
_G.environ = require("services.environ")

function main.getCommands() 
    local handlers = {}
    table.insert(handlers, require("view.run").getHandlerStat())
    return handlers
end

return main
