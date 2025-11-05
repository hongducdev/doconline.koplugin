--[[--
VNExpress news source implementation.

@module sources.vnexpress
--]]--

local NewsSource = require("sources/base")
local HttpUtil = require("utils/http")
local logger = require("logger")

local VNExpress = NewsSource:new{
    name = "VNExpress",
    icon = "🇻🇳",
    rss_url = "https://vnexpress.net/rss",
    categories = {
        {id = "tin-moi-nhat", name = "Tin mới nhất", url = "https://vnexpress.net/rss/tin-moi-nhat.rss"},
        {id = "thoi-su", name = "Thời sự", url = "https://vnexpress.net/rss/thoi-su.rss"},
        {id = "the-gioi", name = "Thế giới", url = "https://vnexpress.net/rss/the-gioi.rss"},
        {id = "kinh-doanh", name = "Kinh doanh", url = "https://vnexpress.net/rss/kinh-doanh.rss"},
        {id = "giai-tri", name = "Giải trí", url = "https://vnexpress.net/rss/giai-tri.rss"},
        {id = "the-thao", name = "Thể thao", url = "https://vnexpress.net/rss/the-thao.rss"},
        {id = "phap-luat", name = "Pháp luật", url = "https://vnexpress.net/rss/phap-luat.rss"},
        {id = "giao-duc", name = "Giáo dục", url = "https://vnexpress.net/rss/giao-duc.rss"},
        {id = "suc-khoe", name = "Sức khỏe", url = "https://vnexpress.net/rss/suc-khoe.rss"},
        {id = "doi-song", name = "Đời sống", url = "https://vnexpress.net/rss/doi-song.rss"},
        {id = "du-lich", name = "Du lịch", url = "https://vnexpress.net/rss/du-lich.rss"},
        {id = "khoa-hoc", name = "Khoa học", url = "https://vnexpress.net/rss/khoa-hoc.rss"},
        {id = "so-hoa", name = "Số hóa", url = "https://vnexpress.net/rss/so-hoa.rss"},
        {id = "xe", name = "Xe", url = "https://vnexpress.net/rss/xe.rss"},
    },
}

--[[--
Get list of available categories.

@treturn table Array of category objects
--]]--
function VNExpress:getCategories()
    return self.categories
end

--[[--
Fetch articles from a specific category.

@tparam string category_id The category ID (optional, defaults to "tin-moi-nhat")
@treturn table|nil Array of article objects, or nil on error
@treturn string|nil Error message if failed
--]]--
function VNExpress:fetchArticles(category_id)
    category_id = category_id or "tin-moi-nhat"
    
    -- Find the category URL
    local category_url = nil
    for _, cat in ipairs(self.categories) do
        if cat.id == category_id then
            category_url = cat.url
            break
        end
    end
    
    if not category_url then
        return nil, "Category not found: " .. category_id
    end
    
    logger.dbg("Fetching VNExpress articles from:", category_url)
    
    -- Fetch RSS feed
    local rss_content, err = HttpUtil.fetchUrl(category_url)
    if not rss_content then
        return nil, "Failed to fetch RSS: " .. (err or "unknown error")
    end
    
    -- Parse RSS
    local articles = HttpUtil.parseRSS(rss_content)
    
    -- Clean up article descriptions
    for _, article in ipairs(articles) do
        article.description = HttpUtil.cleanText(article.description)
        article.source = self.name
        article.source_icon = self.icon
    end
    
    logger.dbg("Fetched", #articles, "articles from VNExpress")
    
    return articles, nil
end

--[[--
Fetch the full content of an article.

@tparam string url The URL of the article
@treturn table|nil Article content object, or nil on error
@treturn string|nil Error message if failed
--]]--
function VNExpress:fetchArticleContent(url)
    logger.dbg("Fetching article content from:", url)
    
    -- Fetch article HTML
    local html, err = HttpUtil.fetchUrl(url)
    if not html then
        return nil, "Failed to fetch article: " .. (err or "unknown error")
    end
    
    local article = {}
    
    -- Extract title
    article.title = html:match('<h1[^>]*class="[^"]*title[^"]*"[^>]*>(.-)</h1>') or
                   html:match('<h1[^>]*>(.-)</h1>') or
                   "No title"
    article.title = HttpUtil.stripHtml(article.title)
    
    -- Extract author
    article.author = html:match('<p[^>]*class="[^"]*author[^"]*"[^>]*>(.-)</p>') or ""
    article.author = HttpUtil.stripHtml(article.author)
    
    -- Extract publication date
    article.pubDate = html:match('<span[^>]*class="[^"]*date[^"]*"[^>]*>(.-)</span>') or ""
    article.pubDate = HttpUtil.stripHtml(article.pubDate)
    
    -- Extract article description/summary
    local description = html:match('<p[^>]*class="[^"]*description[^"]*"[^>]*>(.-)</p>') or ""
    description = HttpUtil.stripHtml(description)
    
    -- Extract main content
    -- VNExpress typically uses class "fck_detail" for article content
    -- Try multiple patterns to ensure we capture the full article
    local content = ""
    
    -- Pattern 1: article tag
    if content == "" then
        content = html:match('<article[^>]*class="[^"]*fck_detail[^"]*"[^>]*>(.-)</article>') or ""
    end
    
    -- Pattern 2: div with fck_detail class (greedy match to get all content)
    if content == "" then
        -- Match opening div and find matching closing div
        local start_pos = html:find('<div[^>]*class="[^"]*fck_detail[^"]*"[^>]*>')
        if start_pos then
            local depth = 1
            local pos = html:find('>', start_pos) + 1
            while depth > 0 and pos < #html do
                local next_open = html:find('<div[^>]*>', pos)
                local next_close = html:find('</div>', pos)
                
                if next_close and (not next_open or next_close < next_open) then
                    depth = depth - 1
                    if depth == 0 then
                        content = html:sub(pos, next_close - 1)
                        break
                    end
                    pos = next_close + 6
                elseif next_open then
                    depth = depth + 1
                    pos = html:find('>', next_open) + 1
                else
                    break
                end
            end
        end
    end
    
    -- Pattern 3: content_detail class
    if content == "" then
        content = html:match('<div[^>]*class="[^"]*content_detail[^"]*"[^>]*>(.-)</div>') or ""
    end
    
    -- Pattern 4: Normal article tag
    if content == "" then
        content = html:match('<article[^>]*>(.-)</article>') or ""
    end
    
    -- Clean up content
    -- Remove scripts and styles
    content = content:gsub('<script[^>]*>.-</script>', '')
    content = content:gsub('<style[^>]*>.-</style>', '')
    
    -- Remove images, ads, and other non-text elements
    content = content:gsub('<img[^>]*>', '')
    content = content:gsub('<figure[^>]*>.-</figure>', '')
    content = content:gsub('<div[^>]*class="[^"]*box%-[^"]*"[^>]*>.-</div>', '')
    content = content:gsub('<div[^>]*class="[^"]*ads[^"]*"[^>]*>.-</div>', '')
    content = content:gsub('<div[^>]*class="[^"]*adsbygoogle[^"]*"[^>]*>.-</div>', '')
    
    -- Convert paragraphs to text with newlines
    content = content:gsub('<p[^>]*>(.-)</p>', function(p)
        return HttpUtil.stripHtml(p) .. "\n\n"
    end)
    
    -- Convert line breaks
    content = content:gsub('<br[^>]*>', '\n')
    
    -- Strip remaining HTML
    content = HttpUtil.stripHtml(content)
    
    -- Clean up extra whitespace
    content = content:gsub('\n\n\n+', '\n\n')
    content = content:gsub('^%s+', '')
    content = content:gsub('%s+$', '')
    
    -- Combine description and content
    if description ~= "" then
        article.content = description .. "\n\n" .. content
    else
        article.content = content
    end
    
    article.url = url
    
    logger.dbg("Article content fetched, length:", #article.content)
    
    return article, nil
end

return VNExpress
