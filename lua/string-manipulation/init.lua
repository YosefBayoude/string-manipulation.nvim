local M = {}

M.config = {}

local defaults = {
  -- Default keymaps (all in visual mode)
  keymaps = {
    switch_case = "<leader>sc", -- Main menu (only one enabled by default)
  },
}

--- Get visual selection text and bounds (must be called while in visual mode)
--- @return string|nil text The selected text
--- @return number|nil start_row
--- @return number|nil start_col
--- @return number|nil end_row
--- @return number|nil end_col
local function get_visual_selection()
  local mode = vim.api.nvim_get_mode().mode
  if mode ~= "v" and mode ~= "V" and mode ~= "\22" then
    return nil
  end

  -- Get current visual selection using v (start) and . (cursor)
  local _, csrow, cscol, _ = unpack(vim.fn.getpos("v"))
  local _, cerow, cecol, _ = unpack(vim.fn.getpos("."))

  -- Normalize so start <= end
  local start_row, start_col, end_row, end_col
  if csrow < cerow or (csrow == cerow and cscol <= cecol) then
    start_row, start_col, end_row, end_col = csrow, cscol, cerow, cecol
  else
    start_row, start_col, end_row, end_col = cerow, cecol, csrow, cscol
  end

  -- Get the lines
  local lines = vim.api.nvim_buf_get_lines(0, start_row - 1, end_row, false)

  if #lines == 0 then
    return nil
  end

  -- Extract text from bounds
  local text
  if #lines == 1 then
    text = lines[1]:sub(start_col, end_col)
  else
    -- Multi-line selection
    lines[1] = lines[1]:sub(start_col)
    lines[#lines] = lines[#lines]:sub(1, end_col)
    text = table.concat(lines, "\n")
  end

  return text, start_row, start_col, end_row, end_col
end

--- Apply a conversion function to the visual selection
--- @param converter_fn function
--- @param needs_tokenization boolean
local function apply_conversion(converter_fn, needs_tokenization)
  local text, start_row, start_col, end_row, end_col = get_visual_selection()
  if not text then
    vim.notify("No visual selection", vim.log.levels.WARN)
    return
  end

  local converted
  if needs_tokenization then
    local converters = require("string-manipulation.converters")
    local words = converters.tokenize(text)
    converted = converter_fn(words)
  else
    converted = converter_fn(text)
  end

  -- Replace the text
  vim.api.nvim_buf_set_text(0, start_row - 1, start_col - 1, end_row - 1, end_col, { converted })
end

--- Setup the plugin
--- @param opts table|nil
function M.setup(opts)
  M.config = vim.tbl_deep_extend("force", defaults, opts or {})

  -- Register keymaps if configured
  if M.config.keymaps.switch_case then
    vim.keymap.set("x", M.config.keymaps.switch_case, function()
      M.switch_case_menu()
    end, { desc = "String manipulation" })
  end
end

--- Show the switch case menu picker
function M.switch_case_menu()
  -- CRITICAL: Save selection BEFORE opening picker
  local text, sr, sc, er, ec = get_visual_selection()
  if not text then
    vim.notify("No visual selection", vim.log.levels.WARN)
    return
  end

  -- Exit visual mode
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "nx", false)

  -- Open picker with saved selection
  require("string-manipulation.picker").show_switch_case({
    text = text,
    start_row = sr,
    start_col = sc,
    end_row = er,
    end_col = ec,
  })
end

--- Toggle between two case formats
--- @param format1 string First format name
--- @param format2 string Second format name
function M.toggle(format1, format2)
  local text, start_row, start_col, end_row, end_col = get_visual_selection()
  if not text then
    vim.notify("No visual selection", vim.log.levels.WARN)
    return
  end

  local converters = require("string-manipulation.converters")
  local detectors = require("string-manipulation.detectors")

  -- Detect current format
  local current_format = detectors.detect(text)

  -- Determine which format to convert to
  local target_format
  if current_format == format1 then
    target_format = format2
  else
    target_format = format1
  end

  -- Get converter
  local converter = converters.get_converter(target_format)
  if not converter then
    vim.notify("Unknown format: " .. target_format, vim.log.levels.ERROR)
    return
  end

  -- Convert
  local words = converters.tokenize(text)
  local converted = converter(words)

  -- Replace
  vim.api.nvim_buf_set_text(0, start_row - 1, start_col - 1, end_row - 1, end_col, { converted })
end

--- Convert directly to a specific format
--- @param format string Format name (e.g., "snake_case", "camelCase")
function M.convert_to(format)
  local converters = require("string-manipulation.converters")

  local converter = converters.get_converter(format)
  if not converter then
    vim.notify("Unknown format: " .. format, vim.log.levels.ERROR)
    return
  end

  apply_conversion(converter, true)
end

--- Apply simple case operation (no tokenization)
--- @param operation string Operation name: "uppercase", "lowercase", "capitalize", "invert"
function M.simple_convert(operation)
  local converters = require("string-manipulation.converters")

  local operations = {
    uppercase = converters.to_uppercase,
    lowercase = converters.to_lowercase,
    capitalize = converters.capitalize,
    invert = converters.invert_case,
  }

  local converter = operations[operation]
  if not converter then
    vim.notify("Unknown operation: " .. operation, vim.log.levels.ERROR)
    return
  end

  apply_conversion(converter, false)
end

return M
