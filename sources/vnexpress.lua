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
    local content = html:match('<article[^>]*>(.-)</article>') or
                   html:match('<div[^>]*class="[^"]*fck_detail[^"]*"[^>]*>(.-)</div>') or
                   html:match('<div[^>]*class="[^"]*content_detail[^"]*"[^>]*>(.-)</div>') or
                   ""
    
    -- Clean up content
    -- Remove images, ads, and other non-text elements
    content = content:gsub('<img[^>]*>', '')
    content = content:gsub('<figure[^>]*>.-</figure>', '')
    content = content:gsub('<div[^>]*class="[^"]*box%-.*?</div>', '')
    
    -- Convert paragraphs to text with newlines
    content = content:gsub('<p[^>]*>(.-)</p>', function(p)
        return HttpUtil.stripHtml(p) .. "\n\n"
    end)
    
    -- Strip remaining HTML
    content = HttpUtil.stripHtml(content)
    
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
