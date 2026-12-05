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

local function between_digits(previous_character, next_character)
  return previous_character and next_character and digit:match_str(previous_character) and digit:match_str(next_character)
end

local function needs_space(character, previous_character, next_character)
  if not next_character
    or not space_after:find(character, 1, true)
    or whitespace:match_str(next_character)
    or no_space_before:find(next_character, 1, true)
  then
    return false
  end
  local numeric_separator = character == "．" or character == "，" or character == "："
  return not (numeric_separator and between_digits(previous_character, next_character))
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

--{{{> Qeuroal
vim.api.nvim_create_user_command("FullwidthPunctuation", function(opts)
  for line = opts.line1, opts.line2 do
    local text = vim.fn.getline(line)
    local characters = vim.fn.split(text, "\\zs")
    local after_punctuation = false
    for index, character in ipairs(characters) do
      if after_punctuation and whitespace:match_str(character) then
        characters[index] = ""
      else
        after_punctuation = character:match("^%p$") ~= nil
        if after_punctuation then
          local sentence_dot = character == "." and not between_digits(characters[index - 1], characters[index + 1])
          characters[index] = sentence_dot and "。" or vim.fn.nr2char(character:byte() + 0xFEE0)
        end
      end
    end
    local updated = table.concat(characters)
    if updated ~= text then vim.fn.setline(line, updated) end
  end
end, { range = true, desc = "Convert ASCII punctuation to fullwidth and remove following spaces" })
--<}}}
