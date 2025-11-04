--[[--
Story reader UI component.

@module ui.story_reader
--]]--

local UIManager = require("ui/uimanager")
local InfoMessage = require("ui/widget/infomessage")
local TextViewer = require("ui/widget/textviewer")
local logger = require("logger")
local _ = require("gettext")

local StoryReader = {}

--[[--
Show chapter content in a text viewer.

@tparam table chapter Chapter object with title and content
@tparam function fetch_content_callback Optional callback to fetch full content if not loaded
--]]--
function StoryReader.show(chapter, fetch_content_callback)
    if not chapter then
        UIManager:show(InfoMessage:new{
            text = _("Không có chương nào để hiển thị"),
        })
        return
    end
    
    -- If chapter doesn't have full content yet, try to fetch it
    if (not chapter.content or chapter.content == "") and fetch_content_callback then
        -- Show loading message
        local loading_msg = InfoMessage:new{
            text = _("Đang tải nội dung chương..."),
        }
        UIManager:show(loading_msg)
        
        -- Fetch content
        local full_chapter, err = fetch_content_callback(chapter.url)
        
        UIManager:close(loading_msg)
        
        if not full_chapter then
            UIManager:show(InfoMessage:new{
                text = _("Không thể tải nội dung: ") .. (err or "unknown error"),
                timeout = 3,
            })
            return
        end
        
        chapter = full_chapter
    end
    
    -- Format chapter content
    local text = ""
    
    -- Story title (if available)
    if chapter.story_title and chapter.story_title ~= "" then
        text = text .. chapter.story_title .. "\n"
        text = text .. string.rep("=", math.min(#chapter.story_title, 50)) .. "\n\n"
    end
    
    -- Chapter title
    if chapter.title and chapter.title ~= "" then
        text = text .. chapter.title .. "\n"
        text = text .. string.rep("-", math.min(#chapter.title, 50)) .. "\n\n"
    end
    
    -- Content
    if chapter.content and chapter.content ~= "" then
        text = text .. chapter.content
    else
        text = text .. _("Không có nội dung")
    end
    
    -- URL footer
    if chapter.url then
        text = text .. "\n\n" .. string.rep("-", 50) .. "\n"
        text = text .. _("URL: ") .. chapter.url
    end
    
    -- Use TextViewer for better reading experience
    local viewer = TextViewer:new{
        title = chapter.title or _("Chương truyện"),
        text = text,
        justified = true,
    }
    
    UIManager:show(viewer)
    
    return viewer
end

--[[--
Show story details/preview.

@tparam table story Story object with title, author, and description
--]]--
function StoryReader.showStoryInfo(story)
    if not story then
        UIManager:show(InfoMessage:new{
            text = _("Không có thông tin truyện"),
        })
        return
    end
    
    local text = ""
    
    -- Title
    if story.title and story.title ~= "" then
        text = text .. story.title .. "\n"
        text = text .. string.rep("=", math.min(#story.title, 50)) .. "\n\n"
    end
    
    -- Author
    if story.author and story.author ~= "" then
        text = text .. _("Tác giả: ") .. story.author .. "\n"
    end
    
    -- Status
    if story.status and story.status ~= "" then
        text = text .. _("Trạng thái: ") .. story.status .. "\n"
    end
    
    -- Chapter count
    if story.chapter_count and story.chapter_count > 0 then
        text = text .. _("Số chương: ") .. story.chapter_count .. "\n"
    end
    
    if story.author or story.status or story.chapter_count then
        text = text .. "\n"
    end
    
    -- Description
    if story.description and story.description ~= "" then
        text = text .. _("Giới thiệu:") .. "\n" .. story.description
    end
    
    -- URL
    if story.url then
        text = text .. "\n\n" .. string.rep("-", 50) .. "\n"
        text = text .. _("URL: ") .. story.url
    end
    
    -- Use TextViewer
    local viewer = TextViewer:new{
        title = story.title or _("Thông tin truyện"),
        text = text,
        justified = true,
    }
    
    UIManager:show(viewer)
    
    return viewer
end

return StoryReader
