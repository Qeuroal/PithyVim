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
-- A list bullet or [*] must not pair with an emphasis marker in the body.
local function markdown_body(text)
  local pos = text:match "^[%s>]*()"
  local item = text:match("^[-+*]%s+()", pos) or text:match("^%d+[.)]%s+()", pos)
  if item then return text:match("^%[[ xX%-/<>?*~]%]%f[%s%z]()", item) or item end
  return text:match("^#+%s+()", pos) or pos
end

local markdown_patterns = {
  "%f[`](`+)[^`].-%1",
  "!?%b[]%b()",
  "!?%b[]%b[]",
}

-- Compare the two sides of a delimiter as whitespace (0), punctuation (1) or text (2).
local function flank(text, col)
  if col < 1 or col > #text then return 0 end
  local char = text:sub(col + vim.str_utf_start(text, col), col + vim.str_utf_end(text, col))
  if whitespace:match_str(char) then return 0 end
  return (halfwidth_punctuation[char] or char):find "%p" and 1 or 2
end

local function pair_emphasis(text, marker, columns, ends)
  local open, searched = nil, {}
  for first, after in text:gmatch("()%" .. marker .. "+()") do
    if not columns[first] then
      local left, right = flank(text, first - 1), flank(text, after)
      local both = left == right and (left == 1 or (left == 2 and marker == "*"))
      local pos, length = first, after - first
      if left > right or both then
        -- A failed search also rules out earlier openers for the same kind of closer.
        local kind = length % 3 + (both and 3 or 0)
        local candidate = open
        while candidate and candidate.first > (searched[kind] or 0) and pos < after do
          -- CommonMark's rule of three uses the original lengths, even for partially used runs.
          if (both or candidate.both) and length % 3 ~= 0 and (candidate.length + length) % 3 == 0 then
            candidate = candidate.prev
          else
            local count = math.min(candidate.after - candidate.first, after - pos)
            candidate.after = candidate.after - count
            pos = pos + count
            ends[candidate.after] = pos - 1
            if candidate.after == candidate.first then candidate = candidate.prev end
            open = candidate
          end
        end
        if pos < after then searched[kind] = first - 1 end
      end
      if pos < after and (right > left or both) then
        open = { first = pos, after = after, length = length, both = both, prev = open }
      end
    end
  end
end

local function protect_emphasis(text, body, columns)
  if not text:find("[*_]", body) then return end
  local ends = {}
  pair_emphasis(text, "*", columns, ends)
  pair_emphasis(text, "_", columns, ends)
  -- Mark each byte once even when spans are nested.
  local last = 0
  for column = body, #text do
    if ends[column] then last = math.max(last, ends[column]) end
    if column <= last then columns[column] = true end
  end
end

-- Try a long prefix only at the start of a run, even when the suffix fails.
local function token(chars, suffix) return "%f" .. chars .. chars .. "+" .. suffix end

-- The scheme starts at the first letter, even immediately after punctuation.
local url = "%f[%w.+%-][%d.+%-]*()%a[%w.+%-]*://"
local cjk_separators = "，。！？；：、（）【】《》“”‘’　"
local url_pairs = { ["("] = ")", ["["] = "]", ["（"] = "）", ["【"] = "】" }
local trailing_punctuation = space_after .. "'"

-- Commit a bracketed part only when it closes. Punctuation inside belongs to the URL.
local function url_end(text, pos, unclosed)
  local stack, last = {}, pos - 1
  while pos <= #text and not unclosed[pos] do
    local char = text:match("^.[\128-\191]*", pos)
    if whitespace:match_str(char) then break end
    if url_pairs[char] then
      stack[#stack + 1] = { pos = pos, close = url_pairs[char] }
    elseif #stack > 0 then
      if stack[#stack].close == char then stack[#stack] = nil end
    else
      if cjk_separators:find(char, 1, true) then break end
      if not char:find "[%w%%_~:/?#@$&'*+=.\128-\255%-]" and not text:match("^[,;!][%w%p]", pos) then break end
    end
    pos = pos + #char
    if #stack == 0 then last = pos - 1 end
  end
  -- A later URL in the same word need not scan past an unmatched opener again.
  for _, bracket in ipairs(stack) do
    unclosed[bracket.pos] = true
  end
  return last
end

local path_chars = "[%w_.+~%-/\\\128-\255]"
local path = "%f" .. path_chars .. "[%w_.+~%-\128-\255]*[/\\]" .. path_chars .. "+"
-- A path candidate may end at the space after an operator, as in 1/2+ (3+4).
local numeric_expression = "^[^%d%p]*[+%-]?%d[%d+./%-]*%d[%a/\128-\255]*[+%-]?$"
-- The suffix already accepts digits. Repeating the patch digit would backtrack on a missing '+'.
local build_version = "[vV]?%d+%.%d+%.%d[%w.%-]*%+[%w%-][%w.%-]*"

-- Keep the outer punctuation of e.g. "(/tmp/dir(draft))" outside the path.
local function mask_parentheses(run, replacement)
  if not run:find("(", 1, true) then return end
  local open, paired = {}, {}
  for pos, char in run:gmatch "()([()])" do
    if char == "(" then
      open[#open + 1] = pos
    elseif #open > 0 then
      local left = table.remove(open)
      -- A leading digit would make /, ./ and ../ look like part of a fraction.
      if not run:find("^%.?%.?/", left + 1) then
        paired[left], paired[pos] = replacement, replacement
      end
    end
  end
  return (run:gsub("()[()]", paired))
end

-- Keep byte positions intact. Only parentheses in arithmetic can stand in for digits.
local function path_input(text)
  if not text:find "[/\\]" then return "" end
  local input = text:gsub("（", "((("):gsub("）", ")))")
  if input:find("(", 1, true) then
    input = input:gsub("[()%d.+*/%s%-]+", function(run)
      if run:find "%d" then return mask_parentheses(run, "0") end
    end)
    input = input:gsub("[()%w_.+~%-\128-\255]+", function(run) return mask_parentheses(run, "_") end)
  end
  return vim.fn.substitute(input, "[" .. cjk_separators .. "]", "   ", "g")
end

local technical_patterns = {
  url,
  token("[%w_.+%-]", "@[%w_.%-]+"),
  "%f[%w][A-Za-z]:[/\\]",
  path,
  token("[%w_%-\128-\255]", "%.%a[%w_%-]*"),
  -- A minus separates decimal operands in 3.5-4.5.
  token("[%w_%-]", "%.[%w_]+%.[%w_.%-]+"),
  "%f[%w]v%d+%.[%d.]+",
  "%f[%w.%-]" .. build_version,
  "%f[%w.%-][%w%-]*%-" .. build_version,
}

local function protect_patterns(text, body, columns, patterns)
  local unclosed = {}
  for _, pattern in ipairs(patterns) do
    local input = pattern == path and path_input(text) or text
    local start = body
    while start <= #input do
      local first, last, scheme = input:find(pattern, start)
      if not first then break end
      -- A URL inside Markdown is already protected. Scanning it again can swallow outside prose.
      if pattern == url and not columns[scheme] then
        first, last = scheme, url_end(text, last + 1, unclosed)
      end
      start = last + 1
      if patterns == technical_patterns then
        -- A filename can overlap a URL scheme. Leave the preceding sentence dot outside both.
        while last >= first and (columns[last] or trailing_punctuation:find(text:sub(last, last), 1, true)) do
          last = last - 1
        end
      end
      local numeric = pattern == path and input:sub(first, last):find(numeric_expression)
      for column = first, last do
        if not numeric or text:sub(column, column) == "/" then columns[column] = true end
      end
    end
  end
end

local function protected_columns(text)
  local columns = {}
  local body = markdown_body(text)
  for column = 1, body - 1 do
    columns[column] = true
  end
  -- Pair emphasis after inline code and links, before a URL can consume the closing star.
  protect_patterns(text, body, columns, markdown_patterns)
  protect_emphasis(text, body, columns)
  protect_patterns(text, body, columns, technical_patterns)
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
