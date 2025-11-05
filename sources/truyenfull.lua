--[[--
TruyenFull story source implementation.

@module sources.truyenfull
--]]--

local StorySource = require("sources/story_base")
local HttpUtil = require("utils/http")
local logger = require("logger")

local TruyenFull = StorySource:new{
    name = "TruyenFull",
    icon = "📚",
    base_url = "https://truyenfull.vision",
    genres = {
        {id = "tien-hiep", name = "Tiên Hiệp (Xianxia)"},
        {id = "kiem-hiep", name = "Kiếm Hiệp (Swordplay)"},
        {id = "ngon-tinh", name = "Ngôn Tình (Romance)"},
        {id = "dam-my", name = "Đam Mỹ (Boys Love)"},
        {id = "quan-truong", name = "Quan Trường (Officialdom)"},
        {id = "tro-choi", name = "Trò Chơi (Online Games)"},
        {id = "khoa-huyen", name = "Khoa Huyễn (Science Fiction)"},
        {id = "he-thong", name = "Hệ Thống (System)"},
        {id = "huyen-huyen", name = "Huyền Huyễn (Fantasy)"},
        {id = "di-gioi", name = "Dị Giới (Other World)"},
        {id = "linh-di", name = "Linh Dị (Supernatural)"},
        {id = "quan-su", name = "Quân Sự (Military)"},
        {id = "lich-su", name = "Lịch Sử (History)"},
        {id = "xuyen-khong", name = "Xuyên Không (Time Travel)"},
        {id = "xuyen-nhanh", name = "Xuyên Nhanh (Quick Travel)"},
        {id = "trong-sinh", name = "Trọng Sinh (Rebirth)"},
        {id = "trinh-tham", name = "Trinh Thám (Detective)"},
        {id = "tham-hiem", name = "Thám Hiểm (Adventure)"},
        {id = "linh-di", name = "Linh Dị (Supernatural)"},
        {id = "nguoc-dai", name = "Ngược Đãi (Abuse)"},
        {id = "sung", name = "Sủng (Pet)"},
        {id = "cung-dau", name = "Cung Đấu (Palace Fighting)"},
        {id = "nu-cuong", name = "Nữ Cường (Strong Female)"},
        {id = "gia-dau", name = "Gia Đấu (Family Fighting)"},
        {id = "dong-phuong", name = "Đông Phương (Oriental)"},
        {id = "do-thi", name = "Đô Thị (Urban)"},
        {id = "bach-hop", name = "Bách Hợp (Yuri)"},
        {id = "hai-huoc", name = "Hài Hước (Comedy)"},
        {id = "dien-van", name = "Điền Văn (Pastoral)"},
        {id = "co-dai", name = "Cổ Đại (Ancient)"},
        {id = "mat-the", name = "Mạt Thế (Apocalypse)"},
        {id = "nguoi-lon", name = "Người Lớn (Teen Stories)"},
        {id = "tay-phuong", name = "Tây Phương (Western)"},
        {id = "nu-phu", name = "Nữ Phụ (Female Supporting Character)"},
        {id = "light-novel", name = "Light Novel"},
        {id = "viet-nam", name = "Việt Nam (Vietnam)"},
        {id = "truyen-ngan", name = "Truyện Ngắn (Short Story)"},
        {id = "review-truyen", name = "Review Truyện (Book Review)"},
        {id = "khac", name = "Khác (Other)"},
    },
}

--[[--
Get list of available genres.

@treturn table Array of genre objects
--]]--
function TruyenFull:getGenres()
    return self.genres
end

--[[--
Fetch list of stories from a specific genre.

@tparam string genre_id The genre ID (optional, defaults to homepage)
@tparam number page The page number (optional, defaults to 1)
@treturn table|nil Array of story objects, or nil on error
@treturn string|nil Error message if failed
--]]--
function TruyenFull:fetchStories(genre_id, page)
    page = page or 1
    
    local url
    if genre_id then
        url = string.format("%s/the-loai/%s/trang-%d", self.base_url, genre_id, page)
    else
        url = string.format("%s/trang-%d", self.base_url, page)
    end
    
    logger.dbg("Fetching TruyenFull stories from:", url)
    
    -- Fetch HTML
    local html, err = HttpUtil.fetchUrl(url)
    if not html then
        return nil, "Failed to fetch stories: " .. (err or "unknown error")
    end
    
    local stories = {}
    
    -- Parse story list - try multiple patterns
    -- Pattern 1: <div class="row"> with story info
    for story_block in html:gmatch('<div[^>]*class="[^"]*row[^"]*"[^>]*>.-<h3[^>]*class="[^"]*truyen%-title[^"]*".-</h3>.-</div>') do
        local story = {}
        
        -- Extract story URL and title from <a> tag in h3
        local href, title = story_block:match('<h3[^>]*class="[^"]*truyen%-title[^"]*"[^>]*>.-<a[^>]*href="([^"]*)"[^>]*title="[^"]*">([^<]+)</a>')
        if not href then
            href, title = story_block:match('<h3[^>]*>.-<a[^>]*href="([^"]*)"[^>]*>([^<]+)</a>')
        end
        
        if href and title then
            -- Build full URL
            if href:match('^http') then
                story.url = href
            else
                story.url = self.base_url .. href
            end
            story.title = HttpUtil.stripHtml(title)
            
            -- Extract story ID/slug from URL
            story.id = href:match('/([^/]+)/?$') or href:match('([^/]+)$')
        end
        
        -- Extract author
        local author = story_block:match('<span[^>]*class="[^"]*author[^"]*"[^>]*>([^<]+)</span>')
        if author then
            story.author = HttpUtil.stripHtml(author)
        else
            story.author = ""
        end
        
        -- Extract chapter count
        local chapter_text = story_block:match('<span[^>]*class="[^"]*chapter%-text[^"]*"[^>]*>([^<]+)</span>')
        if chapter_text then
            story.chapter_count = tonumber(chapter_text:match('%d+')) or 0
        else
            story.chapter_count = 0
        end
        
        -- Extract status
        local status = story_block:match('<span[^>]*class="[^"]*label[^"]*"[^>]*>([^<]+)</span>')
        if status then
            story.status = HttpUtil.stripHtml(status)
        else
            story.status = "Đang cập nhật"
        end
        
        if story.title and story.url then
            story.source = self.name
            story.source_icon = self.icon
            story.description = "" -- Description not in list view
            table.insert(stories, story)
        end
    end
    
    logger.dbg("Fetched", #stories, "stories from TruyenFull")
    
    return stories, nil
end

--[[--
Fetch list of chapters for a story.

@tparam string story_id The story ID
@treturn table|nil Array of chapter objects, or nil on error
@treturn string|nil Error message if failed
--]]--
function TruyenFull:fetchChapters(story_id)
    local url = string.format("%s/%s", self.base_url, story_id)
    
    logger.dbg("Fetching chapters from:", url)
    
    -- Fetch story page HTML
    local html, err = HttpUtil.fetchUrl(url)
    if not html then
        return nil, "Failed to fetch chapters: " .. (err or "unknown error")
    end
    
    local chapters = {}
    local order = 1
    
    -- Detect total pages from pagination
    local total_pages = tonumber(html:match('<input[^>]*id="total%-page"[^>]*value="(%d+)"')) or 1
    logger.dbg("Total chapter pages:", total_pages)
    
    -- Function to parse chapters from HTML
    local function parseChaptersFromHtml(page_html)
        for chapter_block in page_html:gmatch('<li[^>]*>.-</li>') do
            local href, full_title = chapter_block:match('<a[^>]*href="([^"]*)"[^>]*title="([^"]*)"')
            
            if href and href:match('chuong%-') then
                local chapter = {}
                
                if href:match('^http') then
                    chapter.url = href
                else
                    chapter.url = self.base_url .. href
                end
                
                local simple_title = chapter_block:match('<span[^>]*class="[^"]*chapter%-text[^"]*"[^>]*>.-</span>([^<]+)</a>')
                if simple_title then
                    chapter.title = HttpUtil.stripHtml(simple_title)
                else
                    chapter.title = full_title:match('ChÆ°Æ¡ng%s*(.+)$') or full_title
                    chapter.title = HttpUtil.stripHtml(chapter.title)
                end
                
                chapter.id = href:match('/([^/]+)/?$') or href:match('([^/]+)$')
                chapter.order = order
                order = order + 1
                
                table.insert(chapters, chapter)
            end
        end
    end
    
    -- Parse first page
    parseChaptersFromHtml(html)
    
    -- Fetch remaining pages if there are more
    for page = 2, total_pages do
        local page_url = string.format("%s/%s/trang-%d/", self.base_url, story_id, page)
        logger.dbg("Fetching chapter page:", page_url)
        
        local page_html, page_err = HttpUtil.fetchUrl(page_url)
        if page_html then
            parseChaptersFromHtml(page_html)
        else
            logger.warn("Failed to fetch page", page, ":", page_err)
        end
    end
    
    logger.dbg("Fetched", #chapters, "chapters across", total_pages, "pages")
    
    return chapters, nil
end

--[[--
Fetch the content of a chapter.

@tparam string chapter_url The URL of the chapter
@treturn table|nil Chapter content object, or nil on error
@treturn string|nil Error message if failed
--]]--
function TruyenFull:fetchChapterContent(chapter_url)
    logger.dbg("Fetching chapter content from:", chapter_url)
    
    -- Fetch chapter HTML
    local html, err = HttpUtil.fetchUrl(chapter_url)
    if not html then
        return nil, "Failed to fetch chapter: " .. (err or "unknown error")
    end
    
    -- Remove all script tags and their content (including debugger traps)
    html = html:gsub('<script[^>]*>.-</script>', '')
    html = html:gsub('<SCRIPT[^>]*>.-</SCRIPT>', '')
    
    local chapter = {}
    
    -- Extract story title - try multiple patterns
    chapter.story_title = html:match('<a[^>]*class="[^"]*truyen%-title[^"]*"[^>]*>([^<]+)</a>') or
                         html:match('<h3[^>]*class="[^"]*title[^"]*"[^>]*>.-<a[^>]*>([^<]+)</a>') or
                         html:match('<a[^>]*href="[^"]*"[^>]*title="[^"]*">([^<]+)</a>') or ""
    chapter.story_title = HttpUtil.stripHtml(chapter.story_title)
    
    -- Extract chapter title - try multiple patterns
    chapter.title = html:match('<h2[^>]*class="[^"]*chapter%-title[^"]*"[^>]*>([^<]+)</h2>') or
                   html:match('<h1[^>]*class="[^"]*chapter%-title[^"]*"[^>]*>([^<]+)</h1>') or
                   html:match('<div[^>]*class="[^"]*chapter%-title[^"]*"[^>]*>([^<]+)</div>') or ""
    chapter.title = HttpUtil.stripHtml(chapter.title)
    
    -- Extract chapter content
    -- The content is inside: <div id="chapter-c" class="chapter-c" itemprop="articleBody">...</div>
    -- Content ends with <hr class="chapter-end">
    local content = ""
    
    -- Find the chapter-c div start position
    local div_start = html:find('<div[^>]*id="chapter%-c"')
    if div_start then
        -- Find the closing </div> before the chapter-end hr
        local chapter_end_hr_pos = html:find('<hr[^>]*class="[^"]*chapter%-end', div_start)
        
        if chapter_end_hr_pos then
            -- Extract everything between div start and hr
            local working_section = html:sub(div_start, chapter_end_hr_pos - 1)
            
            -- Get content after the opening div tag
            chapter_div = working_section:match('<div[^>]*id="chapter%-c"[^>]*>(.+)$')
            
            if chapter_div then
                -- Find and remove the closing </div> tag at the end
                chapter_div = chapter_div:match('^(.+)</div>%s*$') or chapter_div
                
                -- Remove ads divs and other unwanted content
                chapter_div = chapter_div:gsub('<div[^>]*class="[^"]*ads[^"]*"[^>]*>.-</div>', '')
                chapter_div = chapter_div:gsub('<div[^>]*id="ads[^"]*"[^>]*>.-</div>', '')
                
                content = chapter_div
            end
        end
    end
    
    if not content or content == "" then
        -- Fallback: try simpler patterns with greedy matching
        content = html:match('<div[^>]*id="chapter%-c"[^>]*>(.+)</div>%s*<hr[^>]*class="[^"]*chapter%-end') or
                 html:match('<div[^>]*id="chapter%-c"[^>]*>(.+)</div>') or ""
    end
    
    -- Clean up content
    -- Remove ads, scripts, and unwanted elements
    content = content:gsub('<script[^>]*>.-</script>', '')
    content = content:gsub('<style[^>]*>.-</style>', '')
    content = content:gsub('<div[^>]*class="[^"]*ads[^"]*"[^>]*>.-</div>', '')
    content = content:gsub('<div[^>]*class="[^"]*banner[^"]*"[^>]*>.-</div>', '')
    content = content:gsub('<ins[^>]*>.-</ins>', '')
    
    -- First, convert <br> tags to newlines before processing paragraphs
    content = content:gsub('<br[^>]*/?>', '\n')
    content = content:gsub('<BR[^>]*/?>', '\n')
    
    -- Convert paragraphs to text with double newlines for separation
    -- Use a more robust pattern to handle nested tags
    local result = {}
    for p_content in content:gmatch('<p[^>]*>(.-)</p>') do
        -- Strip HTML from paragraph content
        local text = HttpUtil.stripHtml(p_content)
        -- Trim whitespace
        text = text:gsub('^%s+', ''):gsub('%s+$', '')
        if text and text ~= "" then
            table.insert(result, text)
        end
    end
    
    -- If we found paragraphs, join them with double newlines
    if #result > 0 then
        content = table.concat(result, "\n\n")
    else
        -- Fallback: strip HTML from the whole content
        content = HttpUtil.stripHtml(content)
    end
    
    -- Clean up extra whitespace
    content = content:gsub('\n\n\n+', '\n\n')  -- Replace 3+ newlines with 2
    content = content:gsub('^%s+', '')  -- Remove leading whitespace
    content = content:gsub('%s+$', '')  -- Remove trailing whitespace
    content = content:gsub('  +', ' ')  -- Replace multiple spaces with single space
    
    chapter.content = content
    chapter.url = chapter_url
    
    logger.dbg("Chapter content fetched, length:", #chapter.content)
    
    return chapter, nil
end

return TruyenFull
