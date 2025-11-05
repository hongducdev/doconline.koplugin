--[[--
Article reader UI component.

@module ui.article_reader
--]]--

local UIManager = require("ui/uimanager")
local InfoMessage = require("ui/widget/infomessage")
local TextViewer = require("ui/widget/textviewer")
local logger = require("logger")
local _ = require("gettext")

local ArticleReader = {}

--[[--
Show article content in a text viewer.

@tparam table article Article object with title and content
@tparam function fetch_content_callback Optional callback to fetch full content if not loaded
--]]--
function ArticleReader.show(article, fetch_content_callback)
    if not article then
        UIManager:show(InfoMessage:new{
            text = _("Không có bài viết nào để hiển thị"),
        })
        return
    end
    
    -- If article doesn't have full content yet, try to fetch it
    if (not article.content or article.content == "") and fetch_content_callback then
        -- Show loading message
        local loading_msg = InfoMessage:new{
            text = _("Đang tải nội dung bài viết..."),
        }
        UIManager:show(loading_msg)
        
        -- Fetch content asynchronously (simulated with callback)
        local full_article, err = fetch_content_callback(article.link or article.url)
        
        UIManager:close(loading_msg)
        
        if not full_article then
            UIManager:show(InfoMessage:new{
                text = _("Không thể tải nội dung: ") .. (err or "unknown error"),
                timeout = 3,
            })
            return
        end
        
        article = full_article
    end
    
    -- Format article content
    local text = ""
    
    -- Title
    if article.title and article.title ~= "" then
        text = text .. article.title .. "\n"
        text = text .. string.rep("=", math.min(#article.title, 50)) .. "\n\n"
    end
    
    -- Metadata
    if article.author and article.author ~= "" then
        text = text .. _("Tác giả: ") .. article.author .. "\n"
    end
    
    if article.pubDate and article.pubDate ~= "" then
        text = text .. _("Ngày: ") .. article.pubDate .. "\n"
    end
    
    if article.source and article.source ~= "" then
        text = text .. _("Nguồn: ") .. article.source .. "\n"
    end
    
    if article.author or article.pubDate or article.source then
        text = text .. "\n"
    end
    
    -- Content
    if article.content and article.content ~= "" then
        text = text .. article.content
    else
        text = text .. _("Không có nội dung")
    end
    
    -- URL footer
    if article.url or article.link then
        text = text .. "\n\n" .. string.rep("-", 50) .. "\n"
        text = text .. _("URL: ") .. (article.url or article.link)
    end
    
    -- Use TextViewer for better compatibility
    local viewer = TextViewer:new{
        title = article.title or _("Bài viết"),
        text = text,
        justified = true,
        -- Enable font settings
        font_face = G_reader_settings:readSetting("textviewer_font_face") or "Noto Sans",
        font_size = G_reader_settings:readSetting("textviewer_font_size") or 20,
    }
    
    UIManager:show(viewer)
    
    return viewer
end

--[[--
Show article preview with description only.

@tparam table article Article object with title and description
--]]--
function ArticleReader.showPreview(article)
    if not article then
        UIManager:show(InfoMessage:new{
            text = _("Không có bài viết nào để hiển thị"),
        })
        return
    end
    
    local text = ""
    
    if article.title and article.title ~= "" then
        text = article.title .. "\n\n"
    end
    
    if article.description and article.description ~= "" then
        text = text .. article.description
    else
        text = text .. _("Không có nội dung")
    end
    
    UIManager:show(InfoMessage:new{
        text = text,
        timeout = 5,
    })
end

return ArticleReader
