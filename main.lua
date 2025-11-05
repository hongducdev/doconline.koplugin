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
local TruyenFull = require("sources/truyenfull")
local ArticleList = require("ui/article_list")
local ArticleReader = require("ui/article_reader")
local StoryList = require("ui/story_list")
local StoryReader = require("ui/story_reader")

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
    
    -- Initialize story sources
    self.story_sources = {
        truyenfull = TruyenFull:new(),
    }
    
    logger.dbg("DocOnline plugin initialized")
end

function DocOnline:addToMainMenu(menu_items)
    menu_items.doconline = {
        text = _("Đọc Online"),
        sorting_hint = "tools",
        callback = function()
            self:showMainMenu()
        end,
    }
end

--[[--
Show main menu with full screen options.
--]]--
function DocOnline:showMainMenu()
    local Menu = require("ui/widget/menu")
    
    local menu_items = {
        {
            text = _("Đọc Báo"),
            callback = function()
                self:showNewsMenu()
            end,
        },
        {
            text = _("Đọc Truyện"),
            callback = function()
                self:showStoryMenu()
            end,
        },
    }
    
    local main_menu = Menu:new{
        title = _("Đọc Online"),
        item_table = menu_items,
        is_borderless = true,
        is_popout = false,
        onMenuChoice = function(self, item)
            if item.callback then
                item.callback()
            end
        end,
    }
    
    UIManager:show(main_menu)
end

--[[--
Show news source selection menu.
--]]--
function DocOnline:showNewsMenu()
    local Menu = require("ui/widget/menu")
    
    local menu_items = {
        {
            text = "VNExpress",
            callback = function()
                self:showVNExpressMenu()
            end,
        },
        {
            text = _("[Thêm nguồn tin khác...]"),
            enabled_func = function() return false end,
        },
    }
    
    local news_menu = Menu:new{
        title = _("Chọn nguồn báo"),
        item_table = menu_items,
        is_borderless = true,
        is_popout = false,
        onMenuChoice = function(self, item)
            if item.callback then
                item.callback()
            end
        end,
    }
    
    UIManager:show(news_menu)
end

--[[--
Show story source selection menu.
--]]--
function DocOnline:showStoryMenu()
    local Menu = require("ui/widget/menu")
    
    local menu_items = {
        {
            text = "TruyenFull",
            callback = function()
                self:showTruyenFullMenu()
            end,
        },
        {
            text = _("[Thêm nguồn truyện khác...]"),
            enabled_func = function() return false end,
        },
    }
    
    local story_menu = Menu:new{
        title = _("Chọn nguồn truyện"),
        item_table = menu_items,
        is_borderless = true,
        is_popout = false,
        onMenuChoice = function(self, item)
            if item.callback then
                item.callback()
            end
        end,
    }
    
    UIManager:show(story_menu)
end

--[[--
Get menu structure for news sources.

@treturn table Menu items for news sources
--]]--
function DocOnline:getNewsSourceMenu()
    local menu = {}
    
    -- VNExpress menu
    table.insert(menu, {
        text = "VNExpress",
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
Get menu structure for story sources.

@treturn table Menu items for story sources
--]]--
function DocOnline:getStorySourceMenu()
    local menu = {}
    
    -- TruyenFull menu
    table.insert(menu, {
        text = "TruyenFull",
        callback = function()
            self:showTruyenFullMenu()
        end,
    })
    
    -- Placeholder for future story sources
    table.insert(menu, {
        text = _("[Thêm nguồn truyện khác...]"),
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

--[[--
Show TruyenFull genre menu.
--]]--
function DocOnline:showTruyenFullMenu()
    local truyenfull = self.story_sources.truyenfull
    local genres = truyenfull:getGenres()
    
    StoryList.showGenreMenu(genres, function(genre)
        self:fetchAndShowStories(truyenfull, genre.id)
    end)
end

--[[--
Fetch and show stories from a story source.

@tparam table story_source The story source object
@tparam string genre_id The genre ID to fetch (optional)
--]]--
function DocOnline:fetchAndShowStories(story_source, genre_id)
    -- Show loading message
    local loading_msg = InfoMessage:new{
        text = _("Đang tải danh sách truyện..."),
    }
    UIManager:show(loading_msg)
    
    -- Fetch stories
    local stories, err = story_source:fetchStories(genre_id)
    
    UIManager:close(loading_msg)
    
    if not stories then
        UIManager:show(InfoMessage:new{
            text = _("Đang tải danh sách truyện: ") .. (err or "unknown error"),
            timeout = 3,
        })
        return
    end
    
    -- Show story list
    StoryList.show(stories, function(story)
        self:showStoryChapters(story_source, story)
    end)
end

--[[--
Show chapters for a selected story.

@tparam table story_source The story source object
@tparam table story The story object
--]]--
function DocOnline:showStoryChapters(story_source, story)
    -- Show loading message
    local loading_msg = InfoMessage:new{
        text = _("Đang tải danh sách chương..."),
    }
    UIManager:show(loading_msg)
    
    -- Fetch chapters
    local chapters, err = story_source:fetchChapters(story.id)
    
    UIManager:close(loading_msg)
    
    if not chapters then
        UIManager:show(InfoMessage:new{
            text = _("Không thể tải danh sách chương: ") .. (err or "unknown error"),
            timeout = 3,
        })
        return
    end
    
    -- Store chapters list for navigation
    self.current_chapters = chapters
    self.current_story_source = story_source
    
    -- Show chapter list
    StoryList.showChapters(chapters, story.title, function(chapter)
        -- Find the index of the selected chapter
        local chapter_index = nil
        for i, ch in ipairs(chapters) do
            if ch.id == chapter.id then
                chapter_index = i
                break
            end
        end
        
        self:showChapterContent(story_source, chapter, chapters, chapter_index)
    end)
end

--[[--
Show full chapter content.

@tparam table story_source The story source object
@tparam table chapter The chapter object
@tparam table chapters_list Optional list of all chapters for navigation
@tparam number chapter_index Optional index of current chapter
--]]--
function DocOnline:showChapterContent(story_source, chapter, chapters_list, chapter_index)
    StoryReader.show(
        chapter,
        function(url)
            return story_source:fetchChapterContent(url)
        end,
        chapters_list,
        chapter_index
    )
end

return DocOnline
