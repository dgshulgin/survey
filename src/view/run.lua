local run = {}

local fso = require("fso")

local _context = nil -- локальная копия контекста для использования в виджетах

-- настройки диалогового окна
local setup = {
    -- путь к каталогу для сохранения документов
    in_folder = nil,
}

-- возвращает таблицу название_контроля - значение_контрола для указанного файла 
local function LoadControlValues( path )

    local data = {}

    -- открываем документ, считываем значения упр.элементов
    _context.doWithApplication(function( app )
        
        local doc = app:loadDocument(path)
        local controls = doc:getContentControls()

        for cc in controls:enumerate() do
        
            local cname = cc:getTitle()
            local cval  = nil

            local checkBox = cc:toCheckBox()
            
            if checkBox then
                cval = checkBox:getValue()
                if cval then
                    cval = "Да"
                else
                    cval = "Нет"
                end
            end

            local inputField = cc:toInputField()
            if inputField then
                cval = inputField:getValue()
            end
            
            local picker = cc:toDatePicker()
            if picker then
                cval = picker:getValue()
            end            
            
            local comboBox = cc:toDropList()
            if comboBox then
                local index = comboBox:getValue()
                local coll = comboBox:getChoices()
                cval = coll[index]
            end 

            table.insert(data, { cname, cval })
        end
    end)

    return data
end

-- упорядочивает значения в data соотв порядку ключей order
function ArrangeTable( order, data )
    local ret = {}
    for oi, ov in ipairs(order) do
        for di, dv in pairs(data) do
            if ov == dv[1] then
                table.insert(ret, dv[2])
            end
        end
    end
    return ret
end

function Process()
    _context.doWithDocument(function( doc )

        local docRow = 1
        
        local docHeaderSet = false
        local docHeaderOrder = {}

        for idx, file in fso.dir(setup.in_folder) do

            local data = LoadControlValues(file:path())

            if #data == 0 then
                EditorAPI.messageBox(file:path())
            end

            if not docHeaderSet then

                -- первый обрабатываемый документ задает порядок полей в заголовке
                -- и в таблице, вцелом
                for i,v in ipairs(data) do
                    table.insert(docHeaderOrder, v[1]) -- cname
                end
 
                local colLetter = string.char(string.byte('A') + #data - 1)
                local addr = string.format("A%d:%s%d", docRow, colLetter, docRow)
                docRow = docRow + 1 

                local lineRange = doc:getBlocks():getTable(0):getCellRange(addr)

                local oi = 1
                for cell in lineRange:enumerate() do
                    cell:setFormattedValue(docHeaderOrder[oi])
                    oi = oi + 1
                end                     
                
                docHeaderSet = true  
            end
      
            local colLetter = string.char(string.byte('A') + #data - 1)
            local addr = string.format("A%d:%s%d", docRow, colLetter, docRow)
            docRow = docRow + 1 

            local lineRange = doc:getBlocks():getTable(0):getCellRange(addr)

            local orderedData = ArrangeTable(docHeaderOrder, data)

            local dataIndex = 1
            for cell in lineRange:enumerate() do

                local val = orderedData[dataIndex] --[2]
                if val == nil then val = "nil" end
                cell:setFormattedValue(tostring(val))
                dataIndex = dataIndex + 1
            end

        end

    end)
end


-- UI --

-- выбор папки для сохранения документа --
local lblOut = widgets.Label("Папка с анкетами:", 100, 28)
lblOut:setAlignment(Forms.Alignment_MiddleCenter)

local staticIn = widgets.TextBox("Не выбран", 200, 28)
staticIn:setEnabled(false)

local btnFolder = widgets.Button("...", 30, 28)
btnFolder:setOnClick(function()
    local dlg = ui:FolderDialog {
        Title = "Выбор папки",
        InitialDirectory = nil,
        OnDone = function(path)
            setup.in_folder = path
            staticIn:setText(path)
        end
    }
    _context.showDialog(dlg)
end)
local groupOut = ui:Row{lblOut, staticIn, btnFolder}

-- кнопка запуска процесса формирования документов --
local btnStart = widgets.Button("Сформировать документы", 380, 28)
btnStart:setOnClick(function()

    Process()
    EditorAPI.messageBox("Обработка завершена")

end)

-- диалоговое окно --
local closeButtons = ui:DialogButtons{}
closeButtons:addButton("Закрыть", Forms.DialogButtonRole_Accept)

local mainForm = ui:Dialog{
    Size = Forms.Size(430, 300),
    ui:Column {
        groupOut,
        ui:Spacer{}, 
        btnStart
    }
}

run.getHandlerStat = function()
    return {
        -- Внутренний идентификатор команды
        id       = "run.sort",
        -- Наименование команды в главном меню
        menuItem = 'Статистика',
        -- Функция-обработчик команды
        command = function(context)
            _context = context           
            mainForm:setButtons(closeButtons)
            context.showDialog(mainForm)
        end,
    }
end

return run 
