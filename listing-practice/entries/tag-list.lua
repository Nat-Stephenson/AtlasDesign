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
      pandoc.Pandoc({pandoc.BulletList(items)}),
      "html"
    )
  end

  local author_items = {}

  for _, author in ipairs(doc.meta["tool-author"] or {}) do
    if author.name then
      local name = pandoc.utils.stringify(author.name)
      local content = {}
      local url = author.url and pandoc.utils.stringify(author.url) or ""

      if url:match("^https?://") then
        table.insert(
          content,
          pandoc.Link({pandoc.Str(name)}, url)
        )
      else
        table.insert(content, pandoc.Str(name))
      end

      local affiliations = {}
      local affiliation = author.affiliation

      if affiliation then
        local kind = pandoc.utils.type(affiliation)

        if kind == "Inlines" or kind == "string" then
          table.insert(
            affiliations,
            pandoc.utils.stringify(affiliation)
          )
        else
          for _, value in ipairs(affiliation) do
            table.insert(
              affiliations,
              pandoc.utils.stringify(value)
            )
          end
        end
      end

      if #affiliations > 0 then
        table.insert(content, pandoc.LineBreak())
        table.insert(
          content,
          pandoc.Span(
            {pandoc.Str(table.concat(affiliations, ","))},
            pandoc.Attr("", {"author-affiliation"})
          )
        )
      end

      table.insert(author_items, {pandoc.Plain(content)})
    end
  end

  local author_html = ""

  if #author_items == 1 then
    author_html = pandoc.write(
      pandoc.Pandoc(author_items[1]),
      "html"
    )
  elseif #author_items > 1 then
    author_html = pandoc.write(
      pandoc.Pandoc({pandoc.BulletList(author_items)}),
      "html"
    )
  end

  local pub_info = doc.meta["pub-info"] or {}
  local resource_links = pub_info.links or {}
  local link_items = {}

  for _, link in ipairs(resource_links) do
    if link.name and link.url then
      local name = pandoc.utils.stringify(link.name)
      local url = pandoc.utils.stringify(link.url)

      if url:match("^https?://") then
        table.insert(link_items, {
          pandoc.Plain({
            pandoc.Link({pandoc.Str(name)}, url)
          })
        })
      end
    end
  end

  return doc:walk({
    Para = function(element)
      if pandoc.utils.stringify(element) == "ATLAS_RESOURCE_LINKS" then
        if #link_items > 0 then
          return {
            pandoc.Header(3, {
              pandoc.Str("Resource"),
              pandoc.Space(),
              pandoc.Str("Links")
            }),
            pandoc.BulletList(link_items)
          }
        end

        return {}
      end
    end,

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