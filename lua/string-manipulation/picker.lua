local M = {}
local converters = require("string-manipulation.converters")

--- Show case conversion picker
--- @param saved_selection table { text, start_row, start_col, end_row, end_col }
function M.show_switch_case(saved_selection)
  -- Tokenize the text
  local words = converters.tokenize(saved_selection.text)
  local has_multiline_preview = false

  -- Build items with preview of converted text
  local items = {}
  local formats = {
    { name = "camelCase", converter = converters.to_camel_case, needs_words = true },
    { name = "PascalCase", converter = converters.to_pascal_case, needs_words = true },
    { name = "snake_case", converter = converters.to_snake_case, needs_words = true },
    { name = "SCREAMING_SNAKE_CASE", converter = converters.to_screaming_snake_case, needs_words = true },
    { name = "Capitalized_Snake_Case", converter = converters.to_capitalized_snake_case, needs_words = true },
    { name = "kebab-case", converter = converters.to_kebab_case, needs_words = true },
    { name = "KEBAB-UPPERCASE", converter = converters.to_kebab_uppercase, needs_words = true },
    { name = "dot.case", converter = converters.to_dot_case, needs_words = true },
    { name = "words lowercase", converter = converters.to_words_lowercase, needs_words = true },
    { name = "First word capitalized", converter = converters.to_first_word_capitalized, needs_words = true },
    { name = "Words Capitalized", converter = converters.to_words_capitalized, needs_words = true },
    { name = "UPPERCASE", converter = converters.to_uppercase, needs_words = false },
    { name = "lowercase", converter = converters.to_lowercase, needs_words = false },
    { name = "Capitalize", converter = converters.capitalize, needs_words = false },
    { name = "iNVERT cASE", converter = converters.invert_case, needs_words = false },
  }

  for _, fmt in ipairs(formats) do
    local preview_text
    if fmt.needs_words then
      preview_text = fmt.converter(words)
    else
      preview_text = fmt.converter(saved_selection.text)
    end

    if preview_text:find("\n", 1, true) then
      has_multiline_preview = true
    end

    table.insert(items, {
      text = fmt.name,
      preview_text = preview_text,
      preview = {
        text = preview_text,
        loc = false,
      },
      converter = fmt.converter,
      words = words,
      needs_words = fmt.needs_words,
    })
  end

  -- Check if Snacks is available
  local ok, snacks = pcall(require, "snacks")
  if not ok or not snacks.picker then
    vim.notify("Snacks.nvim picker is not available", vim.log.levels.ERROR)
    return
  end

  snacks.picker.pick({
    title = "String Manipulation",
    items = items,
    preview = has_multiline_preview and "preview" or nil,
    format = function(item, _picker)
      if has_multiline_preview then
        return {
          { item.text, "Comment" },
        }
      end

      -- Show: "snake_case -> my_variable_name"
      return {
        { item.text, "Comment" },
        { " -> ", "Operator" },
        { item.preview_text, "String" },
      }
    end,
    layout = { preset = has_multiline_preview and "vertical" or "select" },
    actions = {
      confirm = function(picker, item)
        picker:close()
        vim.schedule(function()
          -- Apply conversion using saved bounds
          local converted
          if item.needs_words then
            converted = item.converter(item.words)
          else
            converted = item.converter(saved_selection.text)
          end

          -- Replace the text
          vim.api.nvim_buf_set_text(
            0,
            saved_selection.start_row - 1,
            saved_selection.start_col - 1,
            saved_selection.end_row - 1,
            saved_selection.end_col,
            vim.split(converted, "\n", { plain = true })
          )
        end)
      end,
    },
  })
end

return M
