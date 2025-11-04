--[[--
Base class for news sources.

All news source implementations should extend this class.

@module sources.base
--]]--

local NewsSource = {
    name = "Base News Source",
    url = "",
    icon = "📰",
}

function NewsSource:new(o)
    o = o or {}
    setmetatable(o, self)
    self.__index = self
    return o
end

--[[--
Fetch the list of latest articles.

@treturn table Array of article objects with structure:
    {
        title = "Article title",
        description = "Short description",
        link = "Article URL",
        pubDate = "Publication date",
        category = "Category name"
    }
--]]--
function NewsSource:fetchArticles()
    error("fetchArticles() must be implemented by subclass")
end

--[[--
Fetch the full content of an article.

@tparam string url The URL of the article
@treturn table Article content object with structure:
    {
        title = "Article title",
        content = "Full article content (HTML or text)",
        author = "Author name",
        pubDate = "Publication date"
    }
--]]--
function NewsSource:fetchArticleContent(url)
    error("fetchArticleContent() must be implemented by subclass")
end

--[[--
Get the name of the news source.

@treturn string The name of the news source
--]]--
function NewsSource:getName()
    return self.name
end

--[[--
Get the icon for the news source.

@treturn string The icon (emoji or text) for the news source
--]]--
function NewsSource:getIcon()
    return self.icon
end

return NewsSource
