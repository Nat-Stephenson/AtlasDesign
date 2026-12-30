function Pandoc(doc)
    local tags = doc.meta["tool-tags"] or {}
    local items = {}

    for _, tag in ipairs(tags) do
        local text = pandoc.utils.stringify(tag)
        table.insert(items, {pandoc.Plain({pandoc.Str(text)})})
    end

    table.insert(doc.blocks, pandoc.Para({pandoc.Str("Tag list test")}))

    if #items > 0 then
        table.insert(doc.blocks, pandoc.BulletList(items))
    end

    return doc
end