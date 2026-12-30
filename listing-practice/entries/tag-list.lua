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
            end
        end
    })
end