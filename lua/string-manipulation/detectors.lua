local M = {}

--- Detect the case format of the given text
--- @param text string
--- @return string|nil Format name matching converter names, or nil if unclear
function M.detect(text)
  if #text == 0 then
    return nil
  end

  -- Check for separators first
  local has_underscore = text:match("_")
  local has_dash = text:match("%-")
  local has_dot = text:match("%.")
  local has_space = text:match(" ")

  -- Check case patterns
  local has_upper = text:match("%u")
  local has_lower = text:match("%l")
  local all_upper = not text:match("%l") and text:match("%u")
  local all_lower = not text:match("%u") and text:match("%l")

  -- Snake case variants
  if has_underscore then
    if all_upper then
      return "SCREAMING_SNAKE_CASE"
    elseif has_upper and has_lower then
      -- Check if it's Capitalized_Snake_Case (each word starts with uppercase)
      local words = vim.split(text, "_")
      local is_capitalized = true
      for _, word in ipairs(words) do
        if #word > 0 and not word:match("^%u%l*$") then
          is_capitalized = false
          break
        end
      end
      if is_capitalized then
        return "Capitalized_Snake_Case"
      end
    end
    return "snake_case"
  end

  -- Kebab case variants
  if has_dash then
    if all_upper then
      return "KEBAB-UPPERCASE"
    end
    return "kebab-case"
  end

  -- Dot case
  if has_dot then
    return "dot.case"
  end

  -- Space separated variants
  if has_space then
    local words = vim.split(text, " ")
    local first_word_capitalized = #words[1] > 0 and words[1]:match("^%u")
    local all_words_capitalized = true
    local any_word_capitalized = false

    for _, word in ipairs(words) do
      if #word > 0 then
        if word:match("^%u") then
          any_word_capitalized = true
        else
          all_words_capitalized = false
        end
      end
    end

    if all_words_capitalized then
      return "Words Capitalized"
    elseif first_word_capitalized and not any_word_capitalized then
      return "First word capitalized"
    end
    return "words lowercase"
  end

  -- No separators - check for camelCase or PascalCase
  if has_upper and has_lower then
    -- Check if first character is uppercase
    if text:sub(1, 1):match("%u") then
      return "PascalCase"
    else
      return "camelCase"
    end
  end

  -- All one case
  if all_upper then
    return "UPPERCASE"
  elseif all_lower then
    return "lowercase"
  end

  return nil
end

return M
