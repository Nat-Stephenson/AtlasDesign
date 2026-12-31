function Pandoc(doc)
    local tags = doc.meta["tool-tags"] or {}
    local items = {}

    for _, tag in ipairs(tags) do
        local text = pandoc.utils.stringify(tag)
        table.insert(items, {pandoc.Plain({pandoc.Str(text)})})
    end

    local tag_html = ""

    if #items > 0 then
        tag_html = pandoc.write(
pandoc.Pandoc({pandoc.BulletList(items)}), "html"
        )
    end

    local author_items = {}

    for _, author in ipairs(doc.meta["tool-author"] or {}) do
        if author.name then
            local name = pandoc.utils.stringify(author.name)
            table.insert(author_items, {pandoc.Plain({pandoc.Str(name)})})
        end
    end

    local author_html = ""

    if #author_items > 0 then
        author_html = pandoc.write(
            pandoc.Pandoc({pandoc.BulletList(author_items)}), "html"
        )
    end

    return doc:walk({
        RawBlock = function(element)
            if element.format == "html" then
                element.text = element.text:gsub(
                    "ATLAS_TAG_LIST",
                    function() return tag_html end
                )
                return element 
            end
        end,

        RawInline = function(element)
            if element.format == "html" then
                element.text = element.text:gsub(
                    "ATLAS_TAG_LIST",
                    function() return tag_html end
                )
                return element 
            end
        end,

        Str = function(element)
            if element.text == "ATLAS_TAG_LIST" then
                return pandoc.RawInline("html", tag_html)
            elseif element.text == "ATLAS_AUTHOR_LIST" then
                return pandoc.RawInline("html", author_html)
            end
        end
    })
end