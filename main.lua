--[[--
Plugin đọc báo online từ các nguồn tin Việt Nam.

@module koplugin.doconline
--]]--

local Dispatcher = require("dispatcher")  -- luacheck:ignore
local InfoMessage = require("ui/widget/infomessage")
local UIManager = require("ui/uimanager")
local WidgetContainer = require("ui/widget/container/widgetcontainer")
local logger = require("logger")
local _ = require("gettext")

-- Import our modules
local VNExpress = require("sources/vnexpress")
local ArticleList = require("ui/article_list")
local ArticleReader = require("ui/article_reader")

local DocOnline = WidgetContainer:extend{
    name = "doconline",
    is_doc_only = false,
}

function DocOnline:init()
    self.ui.menu:registerToMainMenu(self)
    
    -- Initialize news sources
    self.news_sources = {
        vnexpress = VNExpress:new(),
    }
    
    logger.dbg("DocOnline plugin initialized")
end

function DocOnline:addToMainMenu(menu_items)
    menu_items.doconline = {
        text = _("Đọc Báo Online"),
        sorting_hint = "tools",  -- Changed from "more_tools" to "tools" for top-level access
        sub_item_table = self:getNewsSourceMenu(),
    }
end

--[[--
Get menu structure for news sources.

@treturn table Menu items for news sources
--]]--
function DocOnline:getNewsSourceMenu()
    local menu = {}
    
    -- VNExpress menu
    table.insert(menu, {
        text = "🇻🇳 VNExpress",
        callback = function()
            self:showVNExpressMenu()
        end,
    })
    
    -- Placeholder for future news sources
    table.insert(menu, {
        text = _("[Thêm nguồn tin khác...]"),
        enabled_func = function() return false end,
    })
    
    return menu
end

--[[--
Show VNExpress category menu.
--]]--
function DocOnline:showVNExpressMenu()
    local vnexpress = self.news_sources.vnexpress
    local categories = vnexpress:getCategories()
    
    ArticleList.showCategoryMenu(categories, function(category)
        self:fetchAndShowArticles(vnexpress, category.id)
    end)
end

--[[--
Fetch and show articles from a news source.

@tparam table news_source The news source object
@tparam string category_id The category ID to fetch
--]]--
function DocOnline:fetchAndShowArticles(news_source, category_id)
    -- Show loading message
    local loading_msg = InfoMessage:new{
        text = _("Đang tải tin tức..."),
    }
    UIManager:show(loading_msg)
    
    -- Fetch articles
    local articles, err = news_source:fetchArticles(category_id)
    
    UIManager:close(loading_msg)
    
    if not articles then
        UIManager:show(InfoMessage:new{
            text = _("Không thể tải tin tức: ") .. (err or "unknown error"),
            timeout = 3,
        })
        return
    end
    
    -- Show article list
    ArticleList.show(articles, function(article)
        self:showArticleContent(news_source, article)
    end)
end

--[[--
Show full article content.

@tparam table news_source The news source object
@tparam table article The article object
--]]--
function DocOnline:showArticleContent(news_source, article)
    ArticleReader.show(article, function(url)
        return news_source:fetchArticleContent(url)
    end)
end

return DocOnline