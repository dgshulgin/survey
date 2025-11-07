local survey = {
    apiVersion        = { major = 1, minor = 0},
    applicationId     = { "MyOffice Spreadsheet" },

    extensionID       = "ru.survey",
    extensionName     = 'Обработка анкет', 
    extensionVersion  = {major = 0, minor = 1, patch = 0, build = "1"},
    
    vendor            = "Дмитрий Шульгин",
    
    commandsProvider  = "app/main.lua",
  
	-- необязательные ключи
	description       = "Обработка результатов анкетирования"
}

return survey
