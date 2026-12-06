-- скрапер TVS для загрузки плейлиста "Rutube TV" https://rutube.ru (6/12/26)
-- Copyright © 2017-2026 Nexterr, NEKTO666 | https://github.com/NEKTO606/simpleTV-Scripts
-- ## необходим ##
-- видеоскрипт: rutube.lua
-- ## Переименовать каналы ##
local filter = {
	{'Setanta Sports Plus', 'Setanta Sports+'},
	{'Евроспорт 2', 'Eurosport 2'},
	{'Круглосуточный интернет канал в прямом эфире Липецк 24', 'Липецк 24'},
	{'Иа импульс севера', 'Иа импульс севера'},
	{'Главные новости России и мира сегодня РБК', 'РБК'},
	{'Актуальные события тмк', 'ТМК'},
	{'Тайна т', 'Тайна ТВ'},
	{'Истоки ваш путеводитель в мир качественного контента', 'Истоки'},
	{'Лентв24', 'Лентв 24'},
	{'Akc tv', 'AKC.tv'},
	{'Жар-птица hd канала народов россии', 'Жар-птица HD'},
	{'Hhq исследуем мир вместе', 'HHQ'},
	{'Тивиси восточная сибирь', 'ТИВИСИ'},
	{'Первоуральсктв', 'Первоуральск ТВ'},
	}
	local my_src_name = 'Rutube TV'
	module('rutubetv_pls', package.seeall)
	local function ProcessFilterTableLocal(t)
		if not type(t) == 'table' then return end
		for i = 1, #t do
			t[i].name = tvs_core.tvs_clear_double_space(t[i].name)
			for _, ff in ipairs(filter) do
				if (type(ff) == 'table' and t[i].name == ff[1]) then
					t[i].name = ff[2]
				end
			end
		end
	 return t
	end
	function GetSettings()
	 return {name = my_src_name, sortname = '', scraper = '', m3u = 'out_rutube.m3u', logo = '..\\Channel\\logo\\Icons\\rutubetv.png', TypeSource = 1, TypeCoding = 1, DeleteM3U = 1, RefreshButton = 1, show_progress = 0, AutoBuild = 0, AutoBuildDay = {0, 0, 0, 0, 0, 0, 0}, LastStart = 0, TVS = {add = 1, FilterCH = 1, FilterGR = 1, GetGroup = 1, LogoTVG = 0}, STV = {add = 1, ExtFilter = 1, FilterCH = 1, FilterGR = 1, GetGroup = 1, HDGroup = 1, AutoSearch = 1, AutoNumber = 1, NumberM3U = 0, GetSettings = 1, NotDeleteCH = 0, TypeSkip = 1, TypeFind = 1, TypeMedia = 0, RemoveDupCH = 1}}
	end
	function GetVersion()
	 return 2, 'UTF-8'
	end
	local sum = {}
	local function LoadFromSite(url_new)
		local session = m_simpleTV.Http.New('Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:161.0) Gecko/20100101 Firefox/161.0')
			if not session then return end
		m_simpleTV.Http.SetTimeout(session, 12000)
		local upper = {
			["А"]="а",["Б"]="б",["В"]="в",["Г"]="г",["Д"]="д",["Е"]="е",["Ё"]="ё",
			["Ж"]="ж",["З"]="з",["И"]="и",["Й"]="й",["К"]="к",["Л"]="л",["М"]="м",
			["Н"]="н",["О"]="о",["П"]="п",["Р"]="р",["С"]="с",["Т"]="т",["У"]="у",
			["Ф"]="ф",["Х"]="х",["Ц"]="ц",["Ч"]="ч",["Ш"]="ш",["Щ"]="щ",["Ъ"]="ъ",
			["Ы"]="ы",["Ь"]="ь",["Э"]="э",["Ю"]="ю",["Я"]="я"
		}
		local lower_to_upper = {
			["а"]="А", ["б"]="Б", ["в"]="В", ["г"]="Г", ["д"]="Д", ["е"]="Е", ["ё"]="Ё",
			["ж"]="Ж", ["з"]="З", ["и"]="И", ["й"]="Й", ["к"]="К", ["л"]="Л", ["м"]="М",
			["н"]="Н", ["о"]="О", ["п"]="П", ["р"]="Р", ["с"]="С", ["т"]="Т", ["у"]="У",
			["ф"]="Ф", ["х"]="Х", ["ц"]="Ц", ["ч"]="Ч", ["ш"]="Ш", ["щ"]="Щ", ["ъ"]="Ъ",
			["ы"]="Ы", ["ь"]="Ь", ["э"]="Э", ["ю"]="Ю", ["я"]="Я"
		}
		local rc, answer = m_simpleTV.Http.Request(session, {url = decode64('aHR0cHM6Ly9ydXR1YmUucnUvYXBpL3YyL3ZpZGVvL3N0cmVhbS90dmJyb2FkY2FzdGluZm8vP3R2cHJvZ3JhbW09ZmFsc2UmYWxpYXM9YWxsJmNhdGVnb3J5PTEmcGVyX3BhZ2U9MTAwMA')})
			if rc ~= 200 then return end
		m_simpleTV.Http.Close(session)
		answer = answer:gsub('\\', '\\\\')
		answer = answer:gsub('\\"', '\\\\"')
		answer = answer:gsub('\\/', '/')
		answer = answer:gsub('%[%]', '""')
		require 'json'
		local err, tab = pcall(json.decode, answer)
			if not tab or not tab.results then return end
		local t = {}
			for i = 1, #tab.results do
				local slug = tab.results[i].video_url
				local title = tab.results[i].title
				if slug 
				 and title 
				 and not tab.results[i].is_paid 
				 and tab.results[i].product_id == nil 
				 and tab.results[i].common_subscription_product_codes == '' 
				 then
					t[#t + 1] = {}
					title = unescape3(title)
					title = title:gsub('[\\:",]+', ''):gsub('%?%?', ''):gsub('\194[\171\187]', '')
					title = title:gsub('%.', ' '):gsub(' ! ', ' '):gsub('%s+[%-\226][\128\147\148]*%s*', ' ')
					title = title:gsub("[\208\209][\128-\191]", upper):lower()
					title = title:gsub('\208?\178?%s?эфир\208?\181?', '')
					title = title:gsub('\208?\178?%s?прям[\208\209][\128-\191][\208\209][\128-\191]', '')
					title = title:gsub('онлайн', '')
					title = title:gsub('телеканал[\208\209]?[\128-\191]?', '')
					title = title:gsub('трансляция', '')
					title = title:gsub('православного', '')
					title = title:gsub('круглосуточный', '')
					title = title:gsub('региональный', '')
					title = title:gsub('музыкального', '')
					title = title:gsub('городской', '')
					title = title:gsub('интернет%-канал', '')
					title = title:gsub('RUTUBE', '')
					title = title:gsub('без%s+перерыв[\208\209][\128-\191][\208\209]?[\128-\191]?', '')
					title = title:gsub('24/?7', '')
					title = title:gsub('на русском языке', '')
					title = title:gsub('|.*', '')
					title = title:gsub('%s+', " "):gsub('^%s*(.-)%s*$', '%1')
					title = title:gsub('^%l', string.upper):gsub('^[\208\209][\128-\191]', lower_to_upper)
					t[#t].name = title
					t[#t].address = slug
					if tab.results[i].thumbnail_url ~= '' then
						t[#t].logo = tab.results[i].thumbnail_url
					else
						t[#t].logo = tab.results[i].author.avatar_url or ''
					end
				end
			end
	 return t
	end
	function GetList(UpdateID, m3u_file)
			if not UpdateID then return end
			if not m3u_file then return end
			if not TVSources_var.tmp.source[UpdateID] then return end
		local Source = TVSources_var.tmp.source[UpdateID]
		local t_pls = LoadFromSite()
			if not t_pls or #t_pls == 0 then return end
		t_pls = ProcessFilterTableLocal(t_pls)
		local m3ustr = tvs_core.ProcessFilterTable(UpdateID, Source, t_pls)
		local handle = io.open(m3u_file, 'w+')
			if not handle then return end
		handle:write(m3ustr)
		handle:close()
	 return 'ok'
	end
-- debug_in_file(#t_pls .. '\n')