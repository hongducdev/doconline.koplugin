--[[--
Story list UI component.

@module ui.story_list
--]]--

local UIManager = require("ui/uimanager")
local Menu = require("ui/widget/menu")
local InfoMessage = require("ui/widget/infomessage")
local logger = require("logger")
local _ = require("gettext")

local StoryList = {}

--[[--
Show a list of stories in a menu.

@tparam table stories Array of story objects
@tparam function on_select Callback when a story is selected, receives story object
--]]--
function StoryList.show(stories, on_select)
    if not stories or #stories == 0 then
        UIManager:show(InfoMessage:new{
            text = _("Không có truyện nào"),
        })
        return
    end
    
    -- Convert stories to menu items
    local menu_items = {}
    for _, story in ipairs(stories) do
        -- Truncate title if too long
        local title = story.title
        if #title > 80 then
            title = title:sub(1, 77) .. "..."
        end
        
        -- Format author info
        local author_text = ""
        if story.author and story.author ~= "" then
            author_text = "Tác giả: " .. story.author
        end
        
        -- Format status and chapter count
        local info_text = ""
        if story.status then
            info_text = story.status
        end
        if story.chapter_count and story.chapter_count > 0 then
            if info_text ~= "" then
                info_text = info_text .. " - "
            end
            info_text = info_text .. story.chapter_count .. " chương"
        end
        
        -- Combine all info
        local help_text = ""
        if author_text ~= "" then
            help_text = author_text
        end
        if info_text ~= "" then
            if help_text ~= "" then
                help_text = help_text .. " | "
            end
            help_text = help_text .. info_text
        end
        if story.description and story.description ~= "" then
            local desc = story.description
            if #desc > 100 then
                desc = desc:sub(1, 97) .. "..."
            end
            if help_text ~= "" then
                help_text = help_text .. "\n"
            end
            help_text = help_text .. desc
        end
        
        table.insert(menu_items, {
            text = (story.source_icon or "📚") .. " " .. title,
            help_text = help_text,
            callback = function()
                if on_select then
                    on_select(story)
                end
            end,
        })
    end
    
    -- Create menu widget
    local story_menu = Menu:new{
        title = _("Danh sách truyện"),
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
    
    UIManager:show(story_menu)
    
    return story_menu
end

--[[--
Show a list of chapters in a menu.

@tparam table chapters Array of chapter objects
@tparam string story_title The title of the story
@tparam function on_select Callback when a chapter is selected, receives chapter object
--]]--
function StoryList.showChapters(chapters, story_title, on_select)
    if not chapters or #chapters == 0 then
        UIManager:show(InfoMessage:new{
            text = _("Không có chương nào"),
        })
        return
    end
    
    -- Convert chapters to menu items
    local menu_items = {}
    for _, chapter in ipairs(chapters) do
        table.insert(menu_items, {
            text = chapter.title,
            callback = function()
                if on_select then
                    on_select(chapter)
                end
            end,
        })
    end
    
    -- Create menu widget
    local chapter_menu = Menu:new{
        title = story_title or _("Danh sách chương"),
        item_table = menu_items,
        is_borderless = true,
        is_popout = false,
        title_bar_left_icon = "appbar.menu",
        onMenuChoice = function(self, item)
            if item.callback then
                item.callback()
            end
        end,
    }
    
    UIManager:show(chapter_menu)
    
    return chapter_menu
end

--[[--
Show genre selection menu.

@tparam table genres Array of genre objects with {id, name} fields
@tparam function on_select Callback when a genre is selected, receives genre object
--]]--
function StoryList.showGenreMenu(genres, on_select)
    if not genres or #genres == 0 then
        UIManager:show(InfoMessage:new{
            text = _("Không có thể loại nào"),
        })
        return
    end
    
    local menu_items = {}
    for _, genre in ipairs(genres) do
        table.insert(menu_items, {
            text = genre.name,
            callback = function()
                if on_select then
                    on_select(genre)
                end
            end,
        })
    end
    
    local genre_menu = Menu:new{
        title = _("Chọn thể loại"),
        item_table = menu_items,
        is_borderless = true,
        is_popout = false,
        onMenuChoice = function(self, item)
            if item.callback then
                item.callback()
            end
        end,
    }
    
    UIManager:show(genre_menu)
    
    return genre_menu
end

return StoryList
