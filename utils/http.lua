--[[--
HTTP utilities for fetching and parsing web content.

@module utils.http
--]]--

local logger = require("logger")

local HttpUtil = {}

--[[--
Fetch content from a URL using KOReader's socketutil.

@tparam string url The URL to fetch
@treturn string|nil The response body, or nil on error
@treturn string|nil Error message if failed
--]]--
function HttpUtil.fetchUrl(url)
    local socket = require("socket")
    local http = require("socket.http")
    local ltn12 = require("ltn12")
    
    local response_body = {}
    local request = {
        url = url,
        method = "GET",
        sink = ltn12.sink.table(response_body),
        headers = {
            ["User-Agent"] = "Mozilla/5.0 (compatible; KOReader News Plugin)",
        },
    }
    
    local ok, status_or_err, headers = http.request(request)
    
    if not ok then
        logger.warn("HTTP request failed:", status_or_err)
        return nil, status_or_err
    end
    
    if status_or_err ~= 200 then
        logger.warn("HTTP request returned status:", status_or_err)
        return nil, "HTTP " .. status_or_err
    end
    
    return table.concat(response_body), nil
end

--[[--
Parse RSS/XML content and extract items.

@tparam string xml_content The XML content to parse
@treturn table Array of parsed items
--]]--
function HttpUtil.parseRSS(xml_content)
    local items = {}
    
    -- Simple RSS parser - extract items between <item> tags
    for item_content in xml_content:gmatch("<item>(.-)</item>") do
        local article = {}
        
        -- Extract title
        article.title = item_content:match("<title><!%[CDATA%[(.-)%]%]></title>") or
                       item_content:match("<title>(.-)</title>") or
                       "No title"
        
        -- Extract description
        article.description = item_content:match("<description><!%[CDATA%[(.-)%]%]></description>") or
                            item_content:match("<description>(.-)</description>") or
                            ""
        
        -- Extract link
        article.link = item_content:match("<link><!%[CDATA%[(.-)%]%]></link>") or
                      item_content:match("<link>(.-)</link>") or
                      ""
        
        -- Extract publication date
        article.pubDate = item_content:match("<pubDate>(.-)</pubDate>") or ""
        
        -- Extract category
        article.category = item_content:match("<category><!%[CDATA%[(.-)%]%]></category>") or
                         item_content:match("<category>(.-)</category>") or
                         ""
        
        table.insert(items, article)
    end
    
    return items
end

--[[--
Strip HTML tags from content.

@tparam string html The HTML content
@treturn string The text content without HTML tags
--]]--
function HttpUtil.stripHtml(html)
    if not html then return "" end
    
    -- Remove script and style tags and their content
    html = html:gsub("<script[^>]*>.-</script>", "")
    html = html:gsub("<style[^>]*>.-</style>", "")
    
    -- Remove HTML comments
    html = html:gsub("<!%-%-.-%-%->", "")
    
    -- Remove all HTML tags
    html = html:gsub("<[^>]+>", "")
    
    -- Decode common HTML entities
    html = html:gsub("&nbsp;", " ")
    html = html:gsub("&quot;", '"')
    html = html:gsub("&apos;", "'")
    html = html:gsub("&lt;", "<")
    html = html:gsub("&gt;", ">")
    html = html:gsub("&amp;", "&")
    
    -- Remove extra whitespace
    html = html:gsub("%s+", " ")
    html = html:gsub("^%s+", "")
    html = html:gsub("%s+$", "")
    
    return html
end

--[[--
Clean up article description text.

@tparam string text The text to clean
@treturn string The cleaned text
--]]--
function HttpUtil.cleanText(text)
    if not text then return "" end
    
    text = HttpUtil.stripHtml(text)
    
    -- Remove extra newlines and spaces
    text = text:gsub("\r\n", "\n")
    text = text:gsub("\n\n+", "\n\n")
    text = text:gsub(" +", " ")
    
    return text
end

return HttpUtil
