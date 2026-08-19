-- share clipboard with OS
vim.opt.clipboard:append('unnamedplus,unnamed')

vim.opt.expandtab = true
vim.opt.shiftround = true
vim.opt.shiftwidth = 2
vim.opt.softtabstop = 2
vim.opt.tabstop = 2

vim.opt.scrolloff = 3

vim.opt.whichwrap = 'b,s,h,l,<,>,[,],~'

vim.api.nvim_create_user_command(
	'InitLua',
	function()
		vim.cmd.edit(vim.fn.stdpath('config') .. '/init.lua')
	end,
	{ desc = 'Open init.lua' }
)

-- augroup for this config file
local augroup = vim.api.nvim_create_augroup('init.lua', {})

-- wrapper function to use internal augroup
local function create_autocmd(event, opts)
  vim.api.nvim_create_autocmd(event, vim.tbl_extend('force', {
    group = augroup,
  }, opts))
end

-- https://vim-jp.org/vim-users-jp/2011/02/20/Hack-202.html
create_autocmd('BufWritePre', {
  pattern = '*',
  callback = function(event)
    local dir = vim.fs.dirname(event.file)
    local force = vim.v.cmdbang == 1
    if vim.fn.isdirectory(dir) == 0
        and (force or vim.fn.confirm('"' .. dir .. '" does not exist. Create?', "&Yes\n&No") == 1) then
      vim.fn.mkdir(vim.fn.iconv(dir, vim.opt.encoding:get(), vim.opt.termencoding:get()), 'p')
    end
  end,
  desc = 'Auto mkdir to save file'
})

-- Clone 'mini.nvim' manually in a way that it gets managed by 'mini.deps'
local path_package = vim.fn.stdpath('data') .. '/site/'
local mini_path = path_package .. 'pack/deps/start/mini.nvim'
if not vim.uv.fs_stat(mini_path) then
  vim.cmd('echo "Installing `mini.nvim`" | redraw')
  local clone_cmd = {
    'git', 'clone', '--filter=blob:none',
    'https://github.com/echasnovski/mini.nvim', mini_path
  }
  vim.fn.system(clone_cmd)
  vim.cmd('packadd mini.nvim | helptags ALL')
  vim.cmd('echo "Installed `mini.nvim`" | redraw')
end

-- Set up 'mini.deps' (customize to your liking)
require('mini.deps').setup({ path = { package = path_package } })
local add, now, later = MiniDeps.add, MiniDeps.now, MiniDeps.later

now(function()
  require('mini.icons').setup()
end)

now(function()
  require('mini.basics').setup({
    options = {
      extra_ui = true,
    },
    mappings = {
      option_toggle_prefix = 'm',
    },
  })
end)

later(function()
  require('mini.surround').setup()
end)

later(function()
  local function mode_nx(keys)
    return { mode = 'n', keys = keys }, { mode = 'x', keys = keys }
  end
  local clue = require('mini.clue')
  clue.setup({
    triggers = {
      -- Leader triggers
      mode_nx('<leader>'),

      -- Built-in completion
      { mode = 'i', keys = '<c-x>' },

      -- `g` key
      mode_nx('g'),

      -- Marks
      mode_nx("'"),
      mode_nx('`'),

      -- Registers
      mode_nx('"'),
      { mode = 'i', keys = '<c-r>' },
      { mode = 'c', keys = '<c-r>' },

      -- Window commands
      { mode = 'n', keys = '<c-w>' },

      -- bracketed commands
      { mode = 'n', keys = '[' },
      { mode = 'n', keys = ']' },

      -- `z` key
      mode_nx('z'),

      -- surround
      mode_nx('s'),

      -- text object
      { mode = 'x', keys = 'i' },
      { mode = 'x', keys = 'a' },
      { mode = 'o', keys = 'i' },
      { mode = 'o', keys = 'a' },

      -- option toggle (mini.basics)
      { mode = 'n', keys = 'm' },
    },

    clues = {
      -- Enhance this by adding descriptions for <Leader> mapping groups
      clue.gen_clues.builtin_completion(),
      clue.gen_clues.g(),
      clue.gen_clues.marks(),
      clue.gen_clues.registers({ show_contents = true }),
      clue.gen_clues.windows({ submode_resize = true, submode_move = true }),
      clue.gen_clues.z(),
      { mode = 'n', keys = 'mm', desc = '+mini.map' }
    },
  })
end)

later(function()
  require('mini.diff').setup()
end)

later(function()
  require('mini.git').setup()
end)

now(function()
  require('mini.statusline').setup()
  vim.opt.laststatus = 3
  vim.opt.cmdheight = 0
  -- require('mini.statusline').setup()と同じlaterの中に追加
  create_autocmd({ 'RecordingEnter', 'CmdlineEnter' }, {
    pattern = '*',
    callback = function()
      vim.opt.cmdheight = 1
    end,
  })
  create_autocmd('RecordingLeave', {
    pattern = '*',
    callback = function()
      vim.opt.cmdheight = 0
    end,
  })
  create_autocmd('CmdlineLeave', {
    pattern = '*',
    callback = function()
      if vim.fn.reg_recording() == '' then
        vim.opt.cmdheight = 0
      end
    end,
  })
end)

later(function()
  require('mini.pairs').setup()
end)

now(function()
  require('mini.files').setup()

  vim.api.nvim_create_user_command(
    'Files',
    function()
      MiniFiles.open()
    end,
    { desc = 'Open file exproler' }
  )

  vim.keymap.set('n', '<space>e', function()
    MiniFiles.open()
  end, { desc = 'mini.pick.files' })

  -- Git status integration
  local nsMiniFiles = vim.api.nvim_create_namespace('mini_files_git')
  local gitStatusCache = {}

  local function setupGitHighlights()
    vim.api.nvim_set_hl(0, 'MiniFilesGitStaged', { fg = '#89b4fa' })
    vim.api.nvim_set_hl(0, 'MiniFilesGitChange', { fg = '#fab387' })
    vim.api.nvim_set_hl(0, 'MiniFilesGitDelete', { fg = '#f38ba8' })
    vim.api.nvim_set_hl(0, 'MiniFilesGitUntrack', { fg = '#a6e3a1' })
    vim.api.nvim_set_hl(0, 'MiniFilesGitIgnore', { fg = '#6c7086' })
  end
  setupGitHighlights()
  vim.api.nvim_create_autocmd('ColorScheme', { callback = setupGitHighlights })

  local function mapSymbols(status)
    local statusMap = {
      [' M'] = { symbol = '•', hlGroup = 'MiniFilesGitChange' },
      ['M '] = { symbol = '✹', hlGroup = 'MiniFilesGitChange' },
      ['MM'] = { symbol = '≠', hlGroup = 'MiniFilesGitChange' },
      ['A '] = { symbol = '+', hlGroup = 'MiniFilesGitStaged' },
      ['AA'] = { symbol = '≈', hlGroup = 'MiniFilesGitStaged' },
      ['D '] = { symbol = '-', hlGroup = 'MiniFilesGitDelete' },
      ['AM'] = { symbol = '⊕', hlGroup = 'MiniFilesGitChange' },
      ['AD'] = { symbol = '-•', hlGroup = 'MiniFilesGitChange' },
      ['R '] = { symbol = '→', hlGroup = 'MiniFilesGitChange' },
      ['U '] = { symbol = '‖', hlGroup = 'MiniFilesGitChange' },
      ['UU'] = { symbol = '⇄', hlGroup = 'MiniFilesGitStaged' },
      ['UA'] = { symbol = '⊕', hlGroup = 'MiniFilesGitStaged' },
      ['??'] = { symbol = '?', hlGroup = 'MiniFilesGitUntrack' },
      ['!!'] = { symbol = '!', hlGroup = 'MiniFilesGitIgnore' },
    }
    local result = statusMap[status] or { symbol = '?', hlGroup = 'NonText' }
    return result.symbol, result.hlGroup
  end

  local function parseGitStatus(content)
    local gitStatusMap = {}
    for line in content:gmatch('[^\r\n]+') do
      local status, filePath = string.match(line, '^(..)%s+(.*)')
      if status and filePath then
        local parts = {}
        for part in filePath:gmatch('[^/]+') do
          table.insert(parts, part)
        end
        local currentKey = ''
        for i, part in ipairs(parts) do
          currentKey = i > 1 and (currentKey .. '/' .. part) or part
          if i == #parts then
            gitStatusMap[currentKey] = status
          elseif status ~= '!!' then
            if not gitStatusMap[currentKey] or gitStatusMap[currentKey] == '!!' then
              gitStatusMap[currentKey] = status
            end
          end
        end
      end
    end
    return gitStatusMap
  end

  local function updateMiniWithGit(buf_id, gitStatusMap)
    vim.schedule(function()
      local nlines = vim.api.nvim_buf_line_count(buf_id)
      local cwd = vim.fs.root(buf_id, '.git')
      if not cwd then return end
      local escapedcwd = vim.pesc(vim.fs.normalize(cwd))

      for i = 1, nlines do
        local entry = MiniFiles.get_fs_entry(buf_id, i)
        if not entry then break end
        local relativePath = entry.path:gsub('^' .. escapedcwd .. '/', '')
        local status = gitStatusMap[relativePath]
        if status then
          local symbol, hlGroup = mapSymbols(status)
          vim.api.nvim_buf_set_extmark(buf_id, nsMiniFiles, i - 1, 0, {
            sign_text = symbol,
            sign_hl_group = hlGroup,
            priority = 2,
          })
          -- Color the file name text
          local line = vim.api.nvim_buf_get_lines(buf_id, i - 1, i, false)[1]
          local nameStartCol = line and line:find(vim.pesc(entry.name)) or 0
          if nameStartCol > 0 then
            vim.api.nvim_buf_set_extmark(buf_id, nsMiniFiles, i - 1, nameStartCol - 1, {
              end_col = nameStartCol + #entry.name - 1,
              hl_group = hlGroup,
            })
          end
        end
      end
    end)
  end

  local function updateGitStatus(buf_id)
    local cwd = vim.fs.root(buf_id, '.git')
    if not cwd then return end

    local currentTime = os.time()
    if gitStatusCache[cwd] and currentTime - gitStatusCache[cwd].time < 2 then
      updateMiniWithGit(buf_id, gitStatusCache[cwd].statusMap)
    else
      vim.system(
        { 'git', 'status', '--ignored', '--porcelain' },
        { text = true, cwd = cwd },
        function(content)
          if content.code == 0 then
            local gitStatusMap = parseGitStatus(content.stdout)
            gitStatusCache[cwd] = { time = currentTime, statusMap = gitStatusMap }
            updateMiniWithGit(buf_id, gitStatusMap)
          end
        end
      )
    end
  end

  local git_au = vim.api.nvim_create_augroup('MiniFiles_git', { clear = true })
  vim.api.nvim_create_autocmd('User', {
    group = git_au,
    pattern = 'MiniFilesExplorerOpen',
    callback = function()
      gitStatusCache = {}
      updateGitStatus(vim.api.nvim_get_current_buf())
    end,
  })
  vim.api.nvim_create_autocmd('User', {
    group = git_au,
    pattern = 'MiniFilesExplorerClose',
    callback = function()
      gitStatusCache = {}
    end,
  })
  vim.api.nvim_create_autocmd('User', {
    group = git_au,
    pattern = 'MiniFilesBufferUpdate',
    callback = function(args)
      local bufnr = args.data.buf_id
      local cwd = vim.fs.root(bufnr, '.git')
      if cwd and gitStatusCache[cwd] then
        updateMiniWithGit(bufnr, gitStatusCache[cwd].statusMap)
      else
        updateGitStatus(bufnr)
      end
    end,
  })
end)

later(function()
  require('mini.pick').setup()

  vim.ui.select = MiniPick.ui_select

  vim.keymap.set('n', '<space>f', function()
    MiniPick.builtin.files({ tool = 'git' })
  end, { desc = 'mini.pick.files' })
end)

now(function()
  require('mini.sessions').setup()
end)

now(function()
  require('mini.starter').setup()
end)

later(function()
  local map = require('mini.map')
  map.setup({
    integrations = {
      map.gen_integration.builtin_search(),
      map.gen_integration.diff(),
      map.gen_integration.diagnostic(),
    },
    symbols = {
      scroll_line = '▶',
    }
  })
  vim.keymap.set('n', 'mmf', MiniMap.toggle_focus, { desc = 'MiniMap.toggle_focus' })
  vim.keymap.set('n', 'mms', MiniMap.toggle_side, { desc = 'MiniMap.toggle_side' })
  vim.keymap.set('n', 'mmt', MiniMap.toggle, { desc = 'MiniMap.toggle' })
end)

-- LSP (Neovim 0.11+ native API)
--   各サーバの設定は lsp/<name>.lua に置く。
--   Neovim が runtimepath の lsp/<name>.lua を自動的に vim.lsp.config(<name>) として読み込むため、
--   ここでは lsp/ フォルダを走査して名前を集め、一括で有効化するだけでよい。
--   → 新しいサーバを追加するときは lsp/ にファイルを1つ置くだけ。
later(function()
  -- 各サーバ設定(cmd/filetypes/root_markers 等)の既定値を提供
  add('neovim/nvim-lspconfig')

  local lsp_dir = vim.fn.stdpath('config') .. '/lsp'
  if vim.fn.isdirectory(lsp_dir) == 1 then
    local servers = {}
    for name, type_ in vim.fs.dir(lsp_dir) do
      local server = type_ == 'file' and name:match('^(.+)%.lua$') or nil
      if server then
        table.insert(servers, server)
      end
    end
    if #servers > 0 then
      vim.lsp.enable(servers)
    end
  end

  -- gr系(grn/gra/grr/gri)・K・gO・[d/]d は Neovim 0.11+ の標準マッピング。
  -- 標準に無い定義ジャンプ(gd)だけ補う。
  create_autocmd('LspAttach', {
    callback = function(ev)
      vim.keymap.set('n', 'gd', vim.lsp.buf.definition,
        { buffer = ev.buf, desc = 'Goto definition' })

      -- 標準の補完(<c-x><c-o>相当)を、入力に応じて自動でポップアップさせる。
      vim.lsp.completion.enable(true, ev.data.client_id, ev.buf, { autotrigger = true })
    end,
  })
end)

later(function()
  add('HakonHarnes/img-clip.nvim')
  require('img-clip').setup({
    default = {
      file_name = '%Y-%m-%d-%H-%M-%S', -- 例: 2026-07-01-00-40-07
      prompt_for_file_name = false,    -- ファイル名を聞かずに即保存
      insert_mode_after_paste = false, -- 貼り付け後はノーマルモードのまま
      verbose = false,
    },
    -- markdown は img-clip 既定の ![]($FILE_PATH) を使用。
    -- blog ディレクトリ配下だけ <img> タグにする設定は
    -- <blog>/.img-clip.lua で上書きしている。
  })

  -- クリップボードの画像を保存し、markdown(または img タグ)を挿入
  vim.keymap.set('n', '<space>i', '<cmd>PasteImage<cr>', { desc = 'Paste image from clipboard' })
end)

later(function()
  add('3rd/image.nvim')
  require('image').setup({
    backend = 'kitty',
    processor = 'magick_cli', -- ImageMagick の magick CLI を使う(luarocks 不要)
    -- 画像ファイル(png/jpg 等)を開いたら画像として表示する(VSCode 相当)
    hijack_file_patterns = { '*.png', '*.jpg', '*.jpeg', '*.gif', '*.webp', '*.avif' },
  })
end)

-- クリップボードを汚さない削除（ブラックホールレジスタ）
vim.keymap.set({ 'n', 'x' }, '<space>d', '"_d', { desc = 'Delete to black hole' })
-- x はコピー用途で使わないので、デフォルトでクリップボードを汚さないように上書き
vim.keymap.set({ 'n', 'x' }, 'x', '"_x', { desc = 'Delete char without copying' })

-- ビジュアルでの貼り付け時に、置き換えられたテキストでレジスタを汚さない
vim.keymap.set('x', 'p', '"_dP', { desc = 'Paste without yanking replaced text' })
