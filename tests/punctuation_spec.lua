---@module "luassert"

describe("punctuation protection", function()
  local buf

  before_each(function()
    -- Register the real commands only in this scratch buffer.
    buf = vim.api.nvim_create_buf(false, true)
    local api = { nvim_create_user_command = function(...) vim.api.nvim_buf_create_user_command(buf, ...) end }
    local scoped = setmetatable({ api = api }, { __index = vim })
    local commands = assert(loadfile "lua/pithyvim/config/commands.lua")
    setfenv(commands, setmetatable({ vim = scoped }, { __index = _G }))
    commands()
  end)

  after_each(function() vim.api.nvim_buf_delete(buf, { force = true }) end)

  local function check(text, fullwidth, spaced)
    local function run(name)
      return vim.api.nvim_buf_call(buf, function()
        vim.fn.setline(1, text)
        vim.cmd(name)
        return vim.fn.getline(1)
      end)
    end
    assert.are.equal(fullwidth, run "FullwidthPunctuation")
    assert.are.equal(spaced, run "HalfwidthFormat")
  end

  it("keeps task states after list and blockquote markers", function()
    for _, marker in ipairs { "[ ]", "[x]", "[X]", "[-]", "[/]", "[>]", "[<]", "[?]", "[*]", "[~]" } do
      for _, list in ipairs { "- ", "  + ", "* ", "1. ", "12) ", "> - ", "  > > 3. " } do
        local prefix = list .. marker
        check(prefix, prefix, prefix)
        check(prefix .. " 任务,继续", prefix .. " 任务，继续", prefix .. " 任务, 继续")
      end
    end
  end)

  it("separates task and list stars from emphasis in the body", function()
    for _, prefix in ipairs { "- [*] ", "* ", "> * [*] ", "> 1) [/] " } do
      check(
        prefix .. "完成,下一步 *强调*",
        prefix .. "完成，下一步 *强调*",
        prefix .. "完成, 下一步 *强调*"
      )
    end
    check("**a,b**,再看 **c,d**!", "**a,b**，再看 **c,d**！", "**a,b**, 再看 **c,d**!")
    check("*a,b*,__c,d__", "*a,b*，__c,d__", "*a,b*, __c,d__")
    check("_a,b_,***c,d***", "_a,b_，***c,d***", "_a,b_, ***c,d***")
    check("2 * 3, **a,b**", "2 ＊3，**a,b**", "2 * 3, **a,b**")
    check("> # 标题,正文", "> # 标题，正文", "> # 标题, 正文")
    check("正文[?],继续", "正文［？］，继续", "正文[?], 继续")
  end)

  it("keeps nested emphasis inside a task and formats the following comma", function()
    check("- [ ] *a,b **c** d,e*,f", "- [ ] *a,b **c** d,e*，f", "- [ ] *a,b **c** d,e*, f")
    check("- [*] **a,b *c* d,e**,f", "- [*] **a,b *c* d,e**，f", "- [*] **a,b *c* d,e**, f")
    check("> 1. _a,b __c__ d,e_,f", "> 1. _a,b __c__ d,e_，f", "> 1. _a,b __c__ d,e_, f")
    check("*a,b **c,d***,e", "*a,b **c,d***，e", "*a,b **c,d***, e")
    check("***a,b* c,d**,e", "***a,b* c,d**，e", "***a,b* c,d**, e")
    check("*a,`b*c` d,e*,f", "*a,`b*c` d,e*，f", "*a,`b*c` d,e*, f")
    check("*a,https://a.test/x*,后", "*a,https://a.test/x*，后", "*a,https://a.test/x*, 后")
  end)

  it("opens nested emphasis after punctuation", function()
    for _, item in ipairs { "- [ ] *outer (**a,b**) last*", "> 1. *外层（**a,b**）结尾*" } do
      check(item .. ",after", item .. "，after", item .. ", after")
    end
  end)

  it("keeps bold nested directly inside italic text", function()
    local item = "- [ ] *中文**重点,说明**,结束*"
    check(item .. ",继续", item .. "，继续", item .. ", 继续")
  end)

  it("keeps italic nested directly inside bold text", function()
    local item = "- [x] **中文*重点,说明*结尾**"
    check(item .. ",继续", item .. "，继续", item .. ", 继续")
  end)

  it("switches from bold to italic", function()
    check("- [x] **a***b,c*,d", "- [x] **a***b,c*，d", "- [x] **a***b,c*, d")
    check("**a,b***c,d*,e", "**a,b***c,d*，e", "**a,b***c,d*, e")
  end)

  it("switches from italic to bold", function()
    check("- [x] *a,b***c,d**,e", "- [x] *a,b***c,d**，e", "- [x] *a,b***c,d**, e")
    check("*a***b,c**,d", "*a***b,c**，d", "*a***b,c**, d")
  end)

  it("stops URL protection at the closing emphasis marker", function()
    local emphasized = "- [x] *https://example.org/文档（第二版）?v=1*"
    check(emphasized .. ",next", emphasized .. "，next", emphasized .. ", next")
    local bare = "https://example.org/a,b"
    check(bare, bare, bare)
    check("**" .. bare .. "**,next", "**" .. bare .. "**，next", "**" .. bare .. "**, next")
  end)

  it("keeps the full URL query after nested emphasis in its path", function()
    local url = "- [x] **https://example.org/a*b*c?x=1&y=2**"
    check(url .. ",next", url .. "，next", url .. ", next")
  end)

  it("keeps URL components without protecting surrounding punctuation", function()
    for _, url in ipairs {
      "https://example.com/中文?a=1&b=2",
      "https://[::1]:8080/api?a=1",
      "https://[2001:db8::1]/文档?x=1,2&y=3",
      "https://docs.test/a_(b)/c?q=1",
      "https://docs.test/a_(b_(c))/d?x=1&y=2",
      "https://例子.测试/路径?q=a+b&name=%20#标题",
    } do
      check(url .. ",继续!", url .. "，继续！", url .. ", 继续!")
      check("看(" .. url .. ").", "看（" .. url .. "）。", "看(" .. url .. ").")
      check(url .. "。再看,这里", url .. "。再看，这里", url .. "。再看, 这里")
      check(url .. "。计算1+2", url .. "。计算1＋2", url .. "。计算1+2")
      check("'" .. url .. "'!", "＇" .. url .. "＇！", "'" .. url .. "'!")
    end
    local url = "https://example.org/a_(b)"
    check(url .. "(see also,x)", url .. "（see also，x）", url .. "(see also, x)")
    check(url .. ",再看" .. url .. ".", url .. "，再看" .. url .. "。", url .. ", 再看" .. url .. ".")
  end)

  it("recognizes a URL immediately after sentence punctuation", function()
    local url = "https://example.org/a?x=1"
    check("见..." .. url, "见。。。" .. url, "见... " .. url)
    check("见." .. url, "见。" .. url, "见. " .. url)
    local prefix = ("https://a.test/("):rep(50)
    check(prefix .. url, prefix:gsub("[(]", "（") .. url, prefix .. url)
  end)

  it("keeps Chinese punctuation inside URL parentheses", function()
    local url = "https://example.org/a(甲，乙)?v=1&k=2"
    check(url .. ",继续!", url .. "，继续！", url .. ", 继续!")
  end)

  it("keeps a query following fullwidth parentheses", function()
    local url = "https://example.org/文档（第二版）?v=1&k=2"
    check(url, url, url)
    check("看(" .. url .. "),继续", "看（" .. url .. "），继续", "看(" .. url .. "), 继续")
    url = "https://[::1]/文档（图(甲，乙)）?a=1&b=2"
    check(url .. "。计算1+2", url .. "。计算1＋2", url .. "。计算1+2")
  end)

  it("keeps plus signs in paths and build metadata only", function()
    for _, value in ipairs {
      "/tmp/C++/note-v2.md",
      [[C:\代码\C++\a+b.txt]],
      "src/C++/a+b.lua",
      "/tmp/1/2+3.5",
      "文件1/2+3.md",
      "v1.2.3+build.5",
      "1.2.3-rc.1+linux.42",
    } do
      check(value .. ",后文", value .. "，后文", value .. ", 后文")
    end
    check("1+2, x+y! C++", "1＋2，x＋y！C＋＋", "1+2, x+y! C++")
    check("/tmp/文档，计算1+2", "/tmp/文档，计算1＋2", "/tmp/文档，计算1+2")
    check("1+2/3+4,结果", "1＋2/3＋4，结果", "1+2/3+4, 结果")
  end)

  it("formats arithmetic next to surrounding text", function()
    check("计算1+2/3+4", "计算1＋2/3＋4", "计算1+2/3+4")
    check("计算1/2+3.5元", "计算1/2＋3．5元", "计算1/2+3.5元")
    check("1/2+3.5kg", "1/2＋3．5kg", "1/2+3.5kg")
    check("(1+2)/3+4.5元/天", "（1＋2）/3＋4．5元/天", "(1+2)/3+4.5元/天")
  end)

  it("formats mixed arithmetic around a fraction", function() check("1+2/3-4", "1＋2/3-4", "1+2/3-4") end)

  it("formats decimal points after a fraction", function()
    check("1/2+3.5", "1/2＋3．5", "1/2+3.5")
    check("1/2+3.5-4.5", "1/2＋3．5-4．5", "1/2+3.5-4.5")
  end)

  it("distinguishes a parenthesized numerator from an absolute path", function()
    check("(1+2)/3+4.5", "（1＋2）/3＋4．5", "(1+2)/3+4.5")
    check("计算（1+2）/3+4.5元", "计算（1＋2）/3＋4．5元", "计算（1+2）/3+4.5元")
    check("((1+2)*3)/4+5.6", "（（1＋2）＊3）/4＋5．6", "((1+2)*3)/4+5.6")
    check("/3+4.5", "/3+4.5", "/3+4.5")
  end)

  it("distinguishes numeric paths from fractions inside parentheses", function()
    check("看(./2024),后", "看（./2024），后", "看(./2024), 后")
    check("见（../2024/12/28）,下", "见（../2024/12/28），下", "见（../2024/12/28）, 下")
    check("看(/3+4.5),后", "看（/3+4.5），后", "看(/3+4.5), 后")
    check("算(1/2+3.5),后", "算（1/2＋3．5），后", "算(1/2+3.5), 后")
  end)

  it("keeps a numeric filename after a parenthesized directory name", function()
    for _, path in ipairs { "/tmp/目录（备份）/3+4.5", "/tmp/archive(2024)/3+4.5", "/tmp/(draft)/3+4.5" } do
      check(path, path, path)
    end
    check("看(/tmp/a+b.txt),后", "看（/tmp/a+b.txt），后", "看(/tmp/a+b.txt), 后")
    check("看(/tmp/dir(draft)),后", "看（/tmp/dir(draft)），后", "看(/tmp/dir(draft)), 后")
    check("看(/tmp/archive(2024)),后", "看（/tmp/archive(2024)），后", "看(/tmp/archive(2024)), 后")
  end)

  it("formats the operator before a parenthesized operand", function()
    check("1/2+(3+4)", "1/2＋（3＋4）", "1/2+(3+4)")
    check("1/2+ (3+4)", "1/2＋（3＋4）", "1/2+ (3+4)")
    check("1/2+ 3.5", "1/2＋3．5", "1/2+ 3.5")
    check("1/2+((3+4)*2)", "1/2＋（（3＋4）＊2）", "1/2+((3+4)*2)")
    check("1/2+（3/4）", "1/2＋（3/4）", "1/2+（3/4）")
  end)

  it("keeps build metadata in prefixed version tags", function()
    local tag = "release-v1.2.3+build.5"
    check(tag, tag, tag)
    tag = "tool-2-v1.2.12-rc.1+linux.42"
    check(tag .. ",next", tag .. "，next", tag .. ", next")
  end)

  it("keeps existing Markdown, email and filename boundaries", function()
    for _, value in ipairs { "`x,y`", "[a,b](url)", "![a,b][ref]", "a+b@test.org", "中文.txt", "~/文档/笔记.md" } do
      check(value .. ",继续", value .. "，继续", value .. ", 继续")
    end
  end)

  it("formats long lines even when a separator does not start a filename or path", function()
    local text = ("中"):rep(1600)
    check(text .. ",结束", text .. "，结束", text .. ", 结束")
    check(text .. ".结束", text .. "。结束", text .. ". 结束")
    check(text .. "/:结束", text .. "／：结束", text .. "/: 结束")
    check(text .. ".txt,结束", text .. ".txt，结束", text .. ".txt, 结束")
    local versions = ("1.2.3-"):rep(200)
    check(versions .. "end,ok", versions .. "end，ok", versions .. "end, ok")
  end)
end)
