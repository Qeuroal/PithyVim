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
local digit = vim.regex("^[0-9０-９]")
local space_after = "，。．？！：；"
local no_space_before = ",.?!:;)]}>，。．！？：；）】］｝》〉〕」』”’＞…—、"

local function needs_space(character, previous_character, next_character)
  if not next_character
    or not space_after:find(character, 1, true)
    or whitespace:match_str(next_character)
    or no_space_before:find(next_character, 1, true)
  then
    return false
  end
  local numeric_separator = character == "．" or character == "，" or character == "："
  local between_digits = previous_character and digit:match_str(previous_character) and digit:match_str(next_character)
  return not (numeric_separator and between_digits)
end

local function to_halfwidth_punctuation(text)
  local characters = vim.fn.split(text, "\\zs")
  for index, character in ipairs(characters) do
    local replacement = halfwidth_punctuation[character]
    if replacement then
      if needs_space(character, characters[index - 1], characters[index + 1]) then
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
