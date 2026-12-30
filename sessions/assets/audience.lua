
function Pandoc(doc)
  local who = pandoc.utils.stringify(doc.meta.audience or "all")
  if who == "all" then return doc end
  local out, skip = {}, nil
  for _, b in ipairs(doc.blocks) do
    if b.t == "Header" and (not skip or b.level <= skip) then
      local tagged, keep = false, false
      for _, c in ipairs(b.classes) do
        if c:match("^for%-") then tagged = true; keep = keep or c == "for-" .. who end
      end
      skip = (tagged and not keep) and b.level or nil
    end
    if not skip then table.insert(out, b) end
  end
  doc.blocks = out
  return doc
end
