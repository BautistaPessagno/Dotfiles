vim.g.mapleader = " "

local keymap = vim.keymap -- for conciseness

keymap.set("i", "jk", "<ESC>", { desc = "Exit insert mode with jk" })

keymap.set("n", "<leader>nh", ":nohl<CR>", { desc = "Clear search highlights" })

-- increment/decrement numbers
keymap.set("n", "<leader>+", "<C-a>", { desc = "Increment number" }) -- increment
keymap.set("n", "<leader>-", "<C-x>", { desc = "Decrement number" }) -- decrement

-- window management
keymap.set("n", "<leader>sv", "<C-w>v", { desc = "Split window vertically" }) -- split window vertically
keymap.set("n", "<leader>sh", "<C-w>s", { desc = "Split window horizontally" }) -- split window horizontally
keymap.set("n", "<leader>se", "<C-w>=", { desc = "Make splits equal size" }) -- make split windows equal width & height
keymap.set("n", "<leader>sx", "<cmd>close<CR>", { desc = "Close current split" }) -- close current split window

keymap.set("n", "<leader>to", "<cmd>tabnew<CR>", { desc = "Open new tab" }) -- open new tab
keymap.set("n", "<leader>tx", "<cmd>tabclose<CR>", { desc = "Close current tab" }) -- close current tab
keymap.set("n", "<leader>tn", "<cmd>tabn<CR>", { desc = "Go to next tab" }) --  go to next tab
keymap.set("n", "<leader>tp", "<cmd>tabp<CR>", { desc = "Go to previous tab" }) --  go to previous tab
keymap.set("n", "<leader>tf", "<cmd>tabnew %<CR>", { desc = "Open current buffer in new tab" }) --  move current buffer to new tab

-- Mapear Space+1 ... Space+9
for i = 1, 9 do
  keymap.set("n", "<leader>" .. i, i .. "gt", { noremap = true, silent = true })
end

-- Space+0 -> último tab
vim.keymap.set("n", "<Space>0", ":tablast<CR>", { noremap = true, silent = true })

-- Copy "path:first-last" (relative to the git root), optionally with the code
local function copy_ref(first, last, with_code)
  local path = vim.api.nvim_buf_get_name(0)
  local root = vim.fs.root(path ~= "" and path or vim.uv.cwd(), ".git") or vim.uv.cwd()
  local rel = path ~= "" and (vim.fs.relpath(root, path) or path) or "[unsaved buffer]"
  local ref = first == last and (rel .. ":" .. first) or string.format("%s:%d-%d", rel, first, last)
  local text = ref
  if with_code then
    local code = table.concat(vim.api.nvim_buf_get_lines(0, first - 1, last, false), "\n")
    text = string.format("%s\n```%s\n%s\n```", ref, vim.bo.filetype, code)
  end
  vim.fn.setreg("+", text)
  vim.notify("Copied " .. (with_code and "code from " or "") .. ref)
end

local function visual_lines()
  local a, b = vim.fn.line("v"), vim.fn.line(".")
  vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "nx", false)
  return math.min(a, b), math.max(a, b)
end

keymap.set("x", "<leader>yr", function()
  local a, b = visual_lines()
  copy_ref(a, b, false)
end, { desc = "Copy file:lines reference" })
keymap.set("x", "<leader>yc", function()
  local a, b = visual_lines()
  copy_ref(a, b, true)
end, { desc = "Copy file:lines with code" })
keymap.set("n", "<leader>yr", function()
  local l = vim.fn.line(".")
  copy_ref(l, l, false)
end, { desc = "Copy file:line reference" })
