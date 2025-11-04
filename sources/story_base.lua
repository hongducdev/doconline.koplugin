--[[--
Base class for story sources.

All story source implementations should extend this class.

@module sources.story_base
--]]--

local StorySource = {
    name = "Base Story Source",
    url = "",
    icon = "📖",
}

function StorySource:new(o)
    o = o or {}
    setmetatable(o, self)
    self.__index = self
    return o
end

--[[--
Get list of available genres/categories.

@treturn table Array of genre objects with structure:
    {
        id = "genre-id",
        name = "Genre name"
    }
--]]--
function StorySource:getGenres()
    error("getGenres() must be implemented by subclass")
end

--[[--
Fetch list of stories from a specific genre.

@tparam string genre_id The genre ID (optional)
@tparam number page The page number (optional, defaults to 1)
@treturn table|nil Array of story objects with structure:
    {
        id = "Story ID",
        title = "Story title",
        author = "Author name",
        description = "Short description",
        cover_url = "Cover image URL",
        url = "Story URL",
        status = "Completed/Ongoing",
        chapter_count = 100
    }
@treturn string|nil Error message if failed
--]]--
function StorySource:fetchStories(genre_id, page)
    error("fetchStories() must be implemented by subclass")
end

--[[--
Fetch list of chapters for a story.

@tparam string story_id The story ID
@treturn table|nil Array of chapter objects with structure:
    {
        id = "Chapter ID",
        title = "Chapter title",
        url = "Chapter URL",
        order = 1
    }
@treturn string|nil Error message if failed
--]]--
function StorySource:fetchChapters(story_id)
    error("fetchChapters() must be implemented by subclass")
end

--[[--
Fetch the content of a chapter.

@tparam string chapter_url The URL of the chapter
@treturn table|nil Chapter content object with structure:
    {
        title = "Chapter title",
        content = "Full chapter content (text)",
        story_title = "Story title"
    }
@treturn string|nil Error message if failed
--]]--
function StorySource:fetchChapterContent(chapter_url)
    error("fetchChapterContent() must be implemented by subclass")
end

--[[--
Get the name of the story source.

@treturn string The name of the story source
--]]--
function StorySource:getName()
    return self.name
end

--[[--
Get the icon for the story source.

@treturn string The icon (emoji or text) for the story source
--]]--
function StorySource:getIcon()
    return self.icon
end

return StorySource
