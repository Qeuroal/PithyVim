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
local space_after = ",.?!:;"
local no_space_before = ",.?!:;)]}>，。．！？：；）】］｝》〉〕」』”’＞…—、"

local function between_digits(previous_character, next_character)
  return previous_character and next_character and digit:match_str(previous_character) and digit:match_str(next_character)
end

local function between_ascii_word_chars(previous_character, next_character)
  return previous_character and next_character and (previous_character .. next_character):match("^[%w_][%w_]$")
end

local function needs_space(character, previous_character, next_character)
  local punctuation = halfwidth_punctuation[character] or character
  if not next_character
    or not space_after:find(punctuation, 1, true)
    or whitespace:match_str(next_character)
    or no_space_before:find(next_character, 1, true)
  then
    return false
  end
  local numeric_separator = character ~= "。" and (punctuation == "." or punctuation == "," or punctuation == ":")
  return not (numeric_separator and between_digits(previous_character, next_character))
end

local function to_halfwidth_punctuation(text)
  text = vim.fn.tr(text, "０１２３４５６７８９", "0123456789")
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

local function update_lines(opts, transform)
  for line = opts.line1, opts.line2 do
    local text = vim.fn.getline(line)
    local updated = transform(text)
    if updated ~= text then vim.fn.setline(line, updated) end
  end
end

vim.api.nvim_create_user_command("HalfwidthPunctuation", function(opts)
  update_lines(opts, to_halfwidth_punctuation)
end, { range = true, desc = "Convert fullwidth punctuation and digits on selected lines" })
--<}}}

--{{{> Qeuroal
local protected_patterns = {
  "^%s*[-+*]%s+%[[ xX%-]%]%f[%s%z]",
  "^%s*[-+*]%s+",
  "^%s*%d+[.)]%s+",
  "^%s*#+%s+",
  "^%s*>%s*",
  "(`+)[^`].-%1",
  "!?%b[]%b()",
  "!?%b[]%b[]",
  "%*%*[^*]+%*%*",
  "%*[^*]+%*",
}

local technical_patterns = {
  "[%a][%w+%.%-]*://[%w%%_~:/?#@!$&'*+,;=.%-]+",
  "[%w_.+%-]+@[%w_.%-]+",
  "%f[%w][A-Za-z]:[/\\]",
  "~?[/\\][%w_.%-%/\\\128-\255]+",
  "[%w_.%-\128-\255]+[/\\][%w_.%-%/\\\128-\255]+",
  "[%w_%-\128-\255]+%.[%a][%w_%-]*",
  "[%w_%-]+%.[%w_%-]+%.[%w_.%-]+",
  "%f[%w]v%d+%.[%d.]+",
}

local function protected_columns(text)
  local columns = {}
  for _, patterns in ipairs({ protected_patterns, technical_patterns }) do
    for _, pattern in ipairs(patterns) do
      local start = 1
      while start <= #text do
        local first, last = text:find(pattern, start)
        if not first then break end
        start = last + 1
        if patterns == technical_patterns then
          last = last - #(text:sub(first, last):match("[.,;:!?]+$") or "")
        end
        for column = first, last do
          columns[column] = true
        end
      end
    end
  end
  return columns
end

vim.api.nvim_create_user_command("FullwidthPunctuation", function(opts)
  update_lines(opts, function(text)
    local protected = protected_columns(text)
    local characters = vim.fn.split(text, "\\zs")
    local after_punctuation = false
    local column = 1
    for index, character in ipairs(characters) do
      local preserve = protected[column]
      column = column + #character
      if preserve then
        after_punctuation = false
      elseif after_punctuation and whitespace:match_str(character) then
        characters[index] = ""
      else
        local previous_character, next_character = characters[index - 1], characters[index + 1]
        local sentence_dot = character == "." and not between_digits(previous_character, next_character)
        local identifier_separator = sentence_dot or character == "-" or character == "_"
        local joins_identifier = identifier_separator and between_ascii_word_chars(previous_character, next_character)
        after_punctuation = character:match("^%p$") ~= nil and not joins_identifier
        if after_punctuation then
          characters[index] = sentence_dot and "。" or vim.fn.nr2char(character:byte() + 0xFEE0)
        end
      end
    end
    return table.concat(characters)
  end)
end, { range = true, desc = "Convert ASCII punctuation to fullwidth and remove following spaces" })
--<}}}

--{{{> Qeuroal
vim.api.nvim_create_user_command("HalfwidthFormat", function(opts)
  update_lines(opts, function(text)
    local protected = protected_columns(text)
    local characters = vim.fn.split(text, "\\zs")
    local column = 1
    for index, character in ipairs(characters) do
      local previous_character, next_character = characters[index - 1], characters[index + 1]
      if not protected[column]
        and space_after:find(character, 1, true)
        and needs_space(character, previous_character, next_character)
      then
        local dot_in_word = character == "." and between_ascii_word_chars(previous_character, next_character)
        local before_quote = (character == "." or character == "?" or character == "!")
          and (next_character == '"' or next_character == "'")
        if not dot_in_word and not before_quote then characters[index] = character .. " " end
      end
      column = column + #character
    end
    return table.concat(characters)
  end)
end, { range = true, desc = "Add missing spaces after ASCII punctuation" })
--<}}}
