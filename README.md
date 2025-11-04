# Đọc Báo Online - KOReader Plugin

Plugin đọc báo online cho KOReader với hỗ trợ nhiều nguồn tin Việt Nam.

## Tính năng

- 📰 Đọc tin tức từ VNExpress
- 📱 Giao diện thân thiện, dễ sử dụng
- 🔄 Tự động tải và phân tích RSS feeds
- 📖 Đọc nội dung bài viết đầy đủ
- 🗂️ Hỗ trợ nhiều danh mục tin tức

## Cấu trúc thư mục

```
doconline.koplugin/
├── main.lua              # File chính của plugin, điểm khởi động
├── _meta.lua             # Metadata của plugin
│
├── sources/              # Các nguồn tin tức
│   ├── base.lua         # Lớp cơ sở cho tất cả nguồn tin
│   └── vnexpress.lua    # Triển khai cho VNExpress
│
├── ui/                   # Các component giao diện
│   ├── article_list.lua # Hiển thị danh sách bài viết
│   └── article_reader.lua # Đọc nội dung bài viết
│
└── utils/                # Tiện ích chung
    └── http.lua         # HTTP requests và HTML parsing
```

## Sử dụng

1. Copy thư mục `doconline.koplugin` vào thư mục plugins của KOReader
2. Khởi động lại KOReader
3. Vào Menu → More tools → Đọc Báo Online
4. Chọn nguồn tin (hiện tại: VNExpress)
5. Chọn danh mục
6. Đọc tin!

## VNExpress Categories

Plugin hỗ trợ các danh mục sau từ VNExpress:

- Tin mới nhất
- Thời sự
- Thế giới
- Kinh doanh
- Giải trí
- Thể thao
- Pháp luật
- Giáo dục
- Sức khỏe
- Đời sống
- Du lịch
- Khoa học
- Số hóa
- Xe

## Thêm nguồn tin mới

Để thêm nguồn tin mới, tạo file mới trong thư mục `sources/`:

```lua
-- sources/newsource.lua
local NewsSource = require("sources/base")
local HttpUtil = require("utils/http")

local NewSource = NewsSource:new{
    name = "New Source Name",
    icon = "📰",
}

function NewSource:fetchArticles(category_id)
    -- Implement fetching articles
    -- Return array of article objects
end

function NewSource:fetchArticleContent(url)
    -- Implement fetching full article content
    -- Return article object with full content
end

return NewSource
```

Sau đó thêm vào `main.lua`:

```lua
-- In init()
self.news_sources = {
    vnexpress = VNExpress:new(),
    newsource = NewSource:new(),  -- Add here
}

-- In getNewsSourceMenu()
table.insert(menu, {
    text = "📰 New Source",
    callback = function()
        self:showNewsSourceMenu()
    end,
})
```

## Kiến trúc Module

### Base Class (`sources/base.lua`)
- Định nghĩa interface chung cho tất cả nguồn tin
- Các method cần implement:
  - `fetchArticles()`: Lấy danh sách bài viết
  - `fetchArticleContent(url)`: Lấy nội dung đầy đủ

### HTTP Utils (`utils/http.lua`)
- `fetchUrl(url)`: Tải nội dung từ URL
- `parseRSS(xml)`: Parse RSS/XML feeds
- `stripHtml(html)`: Loại bỏ HTML tags
- `cleanText(text)`: Làm sạch text

### UI Components
- **ArticleList** (`ui/article_list.lua`): Hiển thị danh sách bài viết và categories
- **ArticleReader** (`ui/article_reader.lua`): Hiển thị nội dung bài viết đầy đủ

## Requirements

- KOReader với Lua 5.1+
- LuaSocket (đã có sẵn trong KOReader)
- Internet connection

## License

MIT

## Todo

- [ ] Thêm cache cho bài viết đã đọc
- [ ] Hỗ trợ bookmark bài viết
- [ ] Thêm nhiều nguồn tin khác (Tuổi Trẻ, Thanh Niên, v.v.)
- [ ] Hỗ trợ offline reading
- [ ] Cài đặt tùy chỉnh (font size, timeout, v.v.)
