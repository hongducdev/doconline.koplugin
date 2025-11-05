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
@tparam table chapters_list Optional list of all chapters for navigation
@tparam number current_index Optional current chapter index in the list
--]]--
function StoryReader.show(chapter, fetch_content_callback, chapters_list, current_index)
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
        -- Enable font settings
        font_face = G_reader_settings:readSetting("textviewer_font_face") or "Noto Sans",
        font_size = G_reader_settings:readSetting("textviewer_font_size") or 20,
    }
    
    -- Add navigation buttons if chapters list is provided
    if chapters_list and current_index then
        local ButtonDialog = require("ui/widget/buttondialog")
        
        -- Function to load next chapter
        local function loadNextChapter()
            if current_index < #chapters_list then
                UIManager:close(viewer)
                StoryReader.show(
                    chapters_list[current_index + 1],
                    fetch_content_callback,
                    chapters_list,
                    current_index + 1
                )
            else
                UIManager:show(InfoMessage:new{
                    text = _("Đây là chương cuối cùng"),
                    timeout = 2,
                })
            end
        end
        
        -- Function to load previous chapter
        local function loadPrevChapter()
            if current_index > 1 then
                UIManager:close(viewer)
                StoryReader.show(
                    chapters_list[current_index - 1],
                    fetch_content_callback,
                    chapters_list,
                    current_index - 1
                )
            else
                UIManager:show(InfoMessage:new{
                    text = _("Đây là chương đầu tiên"),
                    timeout = 2,
                })
            end
        end
        
        -- Add menu button for chapter navigation
        viewer.onShowMenu = function()
            local buttons = {
                {
                    {
                        text = _("◀ Chương trước"),
                        enabled = current_index > 1,
                        callback = function()
                            UIManager:close(viewer)
                            loadPrevChapter()
                        end,
                    },
                    {
                        text = _("Chương tiếp ▶"),
                        enabled = current_index < #chapters_list,
                        callback = function()
                            UIManager:close(viewer)
                            loadNextChapter()
                        end,
                    },
                },
                {
                    {
                        text = string.format(_("Chương %d / %d"), current_index, #chapters_list),
                        enabled = false,
                    },
                },
            }
            
            local button_dialog = ButtonDialog:new{
                buttons = buttons,
            }
            UIManager:show(button_dialog)
        end
        
        -- Override page turn to auto-load next chapter at the end
        local original_onTapForward = viewer.onTapForward
        viewer.onTapForward = function(self)
            -- Check if we're at the last page
            if self.charpos and self.charlist and self.charpos >= #self.charlist then
                -- At the end of current chapter, load next
                loadNextChapter()
                return true
            end
            -- Otherwise, normal page turn
            if original_onTapForward then
                return original_onTapForward(self)
            end
        end
        
        -- Override backward page turn
        local original_onTapBackward = viewer.onTapBackward
        viewer.onTapBackward = function(self)
            -- Check if we're at the first page
            if self.charpos and self.charpos <= 1 then
                -- At the beginning of current chapter, load previous
                loadPrevChapter()
                return true
            end
            -- Otherwise, normal page turn
            if original_onTapBackward then
                return original_onTapBackward(self)
            end
        end
    end
    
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
