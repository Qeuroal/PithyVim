--{{{> Qeuroal: CamelToSnake and SnakeToCamel
vim.api.nvim_create_user_command("CamelToSnake", function(opts)
  for line = opts.line1, opts.line2 do
    local text = vim.fn.getline(line)

    text = text:gsub("([A-Z]+)([A-Z][a-z])", "%1_%2")
    text = text:gsub("([a-z0-9])([A-Z])", "%1_%2")
    text = text:lower()

    vim.fn.setline(line, text)
  end
end, { range = true })

vim.api.nvim_create_user_command("SnakeToCamel", function(opts)
  for line = opts.line1, opts.line2 do
    local text = vim.fn.getline(line)

    text = text:gsub("_([a-zA-Z0-9])", function(c)
      return c:upper()
    end)

    vim.fn.setline(line, text)
  end
end, { range = true })
--<}}}

--{{{> Qeuroal
local halfwidth_punctuation = {
  ["，"] = ",",
  ["。"] = ".",
  ["．"] = ".",
  ["！"] = "!",
  ["？"] = "?",
  ["："] = ":",
  ["；"] = ";",
  ["（"] = "(",
  ["）"] = ")",
  ["【"] = "[",
  ["】"] = "]",
  ["［"] = "[",
  ["］"] = "]",
  ["｛"] = "{",
  ["｝"] = "}",
  ["“"] = '"',
  ["”"] = '"',
  ["‘"] = "'",
  ["’"] = "'",
  ["《"] = "<",
  ["》"] = ">",
  ["〈"] = "<",
  ["〉"] = ">",
  ["〔"] = "[",
  ["〕"] = "]",
  ["「"] = '"',
  ["」"] = '"',
  ["『"] = "'",
  ["』"] = "'",
  ["…"] = "...",
  ["—"] = "-",
  ["＂"] = '"',
  ["＇"] = "'",
  ["＜"] = "<",
  ["＞"] = ">",
  ["＃"] = "#",
  ["＄"] = "$",
  ["％"] = "%",
  ["＆"] = "&",
  ["＊"] = "*",
  ["＋"] = "+",
  ["－"] = "-",
  ["／"] = "/",
  ["＝"] = "=",
  ["＠"] = "@",
  ["＼"] = "\\",
  ["＾"] = "^",
  ["＿"] = "_",
  ["｀"] = "`",
  ["｜"] = "|",
  ["～"] = "~",
}

local whitespace = vim.regex([=[^[[:space:]\u0085\u00a0\u1680\u2000-\u200a\u2028\u2029\u202f\u205f\u3000]]=])

local function to_halfwidth_punctuation(text)
  local characters = vim.fn.split(text, "\\zs")
  for index, character in ipairs(characters) do
    local replacement = halfwidth_punctuation[character]
    if replacement then
      local next_character = characters[index + 1]
      local continues_punctuation = next_character == character and (character == "…" or character == "—")
      if next_character and not continues_punctuation and not whitespace:match_str(next_character) then
        replacement = replacement .. " "
      end
      characters[index] = replacement
    end
  end
  return table.concat(characters)
end

vim.api.nvim_create_user_command("HalfwidthPunctuation", function(opts)
  for line = opts.line1, opts.line2 do
    local text = vim.fn.getline(line)
    local updated = to_halfwidth_punctuation(text)
    if updated ~= text then vim.fn.setline(line, updated) end
  end
end, { range = true, desc = "Convert fullwidth punctuation on selected lines" })
--<}}}
