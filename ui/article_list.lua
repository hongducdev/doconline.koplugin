--[[--
Article list UI component.

@module ui.article_list
--]]--

local UIManager = require("ui/uimanager")
local Menu = require("ui/widget/menu")
local InfoMessage = require("ui/widget/infomessage")
local logger = require("logger")
local _ = require("gettext")

local ArticleList = {}

--[[--
Show a list of articles in a menu.

@tparam table articles Array of article objects
@tparam function on_select Callback when an article is selected, receives article object
@tparam table parent_widget The parent widget (for closing)
--]]--
function ArticleList.show(articles, on_select, parent_widget)
    if not articles or #articles == 0 then
        UIManager:show(InfoMessage:new{
            text = _("Không có bài viết nào"),
        })
        return
    end
    
    -- Convert articles to menu items
    local menu_items = {}
    for _, article in ipairs(articles) do
        -- Truncate title if too long
        local title = article.title
        if #title > 80 then
            title = title:sub(1, 77) .. "..."
        end
        
        -- Truncate description if too long
        local description = article.description or ""
        if #description > 120 then
            description = description:sub(1, 117) .. "..."
        end
        
        -- Format menu text
        local menu_text = title
        if article.category and article.category ~= "" then
            menu_text = "[" .. article.category .. "] " .. menu_text
        end
        
        table.insert(menu_items, {
            text = menu_text,
            help_text = description,
            callback = function()
                if on_select then
                    on_select(article)
                end
            end,
        })
    end
    
    -- Create menu widget
    local article_menu = Menu:new{
        title = _("Danh sách bài viết"),
        item_table = menu_items,
        is_borderless = true,
        is_popout = false,
        title_bar_left_icon = "appbar.menu",
        onMenuChoice = function(self, item)
            if item.callback then
                item.callback()
            end
        end,
        onMenuHold = function(self, item)
            -- Could show more details on hold
            return true
        end,
    }
    
    UIManager:show(article_menu)
    
    return article_menu
end

--[[--
Show category selection menu.

@tparam table categories Array of category objects with {id, name} fields
@tparam function on_select Callback when a category is selected, receives category object
--]]--
function ArticleList.showCategoryMenu(categories, on_select)
    if not categories or #categories == 0 then
        UIManager:show(InfoMessage:new{
            text = _("Không có danh mục nào"),
        })
        return
    end
    
    local menu_items = {}
    for _, category in ipairs(categories) do
        table.insert(menu_items, {
            text = category.name,
            callback = function()
                if on_select then
                    on_select(category)
                end
            end,
        })
    end
    
    local category_menu = Menu:new{
        title = _("Chọn danh mục"),
        item_table = menu_items,
        is_borderless = true,
        is_popout = false,
        onMenuChoice = function(self, item)
            if item.callback then
                item.callback()
            end
        end,
    }
    
    UIManager:show(category_menu)
    
    return category_menu
end

return ArticleList
