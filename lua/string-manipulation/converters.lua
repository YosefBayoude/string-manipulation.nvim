local M = {}

--- Tokenize text into words
--- Handles camelCase, PascalCase, snake_case, kebab-case, dot.case, and spaces
--- @param text string
--- @return table words Array of lowercase words
function M.tokenize(text)
  local words = {}

  -- Check if text contains separators
  if text:match("[_%-%. ]") then
    -- Split on separators
    for word in text:gmatch("[^_%-%. ]+") do
      if word ~= "" then
        table.insert(words, word:lower())
      end
    end
  else
    -- Split on case transitions (camelCase/PascalCase)
    local current_word = ""

    for i = 1, #text do
      local char = text:sub(i, i)
      local next_char = text:sub(i + 1, i + 1)
      local prev_char = text:sub(i - 1, i - 1)

      -- Check if this is a boundary
      local is_upper = char:match("%u")
      local next_is_lower = next_char:match("%l")
      local prev_is_lower = prev_char:match("%l")

      current_word = current_word .. char

      -- Boundary conditions:
      -- 1. Current is upper, next is lower (XMLParser: after M, after X if followed by lowercase)
      -- 2. Current is lower, next is upper (camelCase: before C)
      -- 3. End of string
      local at_boundary = false
      if i == #text then
        at_boundary = true
      elseif is_upper and next_is_lower and #current_word > 1 then
        -- Handle acronyms: XMLParser -> XML, Parser
        -- Move the last character to next word
        local last_char = current_word:sub(-1)
        current_word = current_word:sub(1, -2)
        if current_word ~= "" then
          table.insert(words, current_word:lower())
        end
        current_word = last_char
        at_boundary = false
      elseif prev_is_lower and is_upper then
        -- camelCase boundary
        local word_without_last = current_word:sub(1, -2)
        if word_without_last ~= "" then
          table.insert(words, word_without_last:lower())
        end
        current_word = char
        at_boundary = false
      end

      if at_boundary and current_word ~= "" then
        table.insert(words, current_word:lower())
        current_word = ""
      end
    end

    if current_word ~= "" then
      table.insert(words, current_word:lower())
    end
  end

  return words
end

--- Convert words to camelCase
--- @param words table
--- @return string
function M.to_camel_case(words)
  if #words == 0 then
    return ""
  end
  local result = words[1]:lower()
  for i = 2, #words do
    result = result .. words[i]:sub(1, 1):upper() .. words[i]:sub(2):lower()
  end
  return result
end

--- Convert words to PascalCase
--- @param words table
--- @return string
function M.to_pascal_case(words)
  local result = ""
  for _, word in ipairs(words) do
    result = result .. word:sub(1, 1):upper() .. word:sub(2):lower()
  end
  return result
end

--- Convert words to snake_case
--- @param words table
--- @return string
function M.to_snake_case(words)
  return table.concat(
    vim.tbl_map(function(w)
      return w:lower()
    end, words),
    "_"
  )
end

--- Convert words to SCREAMING_SNAKE_CASE
--- @param words table
--- @return string
function M.to_screaming_snake_case(words)
  return table.concat(
    vim.tbl_map(function(w)
      return w:upper()
    end, words),
    "_"
  )
end

--- Convert words to Capitalized_Snake_Case
--- @param words table
--- @return string
function M.to_capitalized_snake_case(words)
  return table.concat(
    vim.tbl_map(function(w)
      return w:sub(1, 1):upper() .. w:sub(2):lower()
    end, words),
    "_"
  )
end

--- Convert words to kebab-case
--- @param words table
--- @return string
function M.to_kebab_case(words)
  return table.concat(
    vim.tbl_map(function(w)
      return w:lower()
    end, words),
    "-"
  )
end

--- Convert words to KEBAB-UPPERCASE
--- @param words table
--- @return string
function M.to_kebab_uppercase(words)
  return table.concat(
    vim.tbl_map(function(w)
      return w:upper()
    end, words),
    "-"
  )
end

--- Convert words to dot.case
--- @param words table
--- @return string
function M.to_dot_case(words)
  return table.concat(
    vim.tbl_map(function(w)
      return w:lower()
    end, words),
    "."
  )
end

--- Convert words to space separated lowercase
--- @param words table
--- @return string
function M.to_words_lowercase(words)
  return table.concat(
    vim.tbl_map(function(w)
      return w:lower()
    end, words),
    " "
  )
end

--- Convert words to space separated with first word capitalized
--- @param words table
--- @return string
function M.to_first_word_capitalized(words)
  if #words == 0 then
    return ""
  end
  local result = { words[1]:sub(1, 1):upper() .. words[1]:sub(2):lower() }
  for i = 2, #words do
    table.insert(result, words[i]:lower())
  end
  return table.concat(result, " ")
end

--- Convert words to space separated with all words capitalized
--- @param words table
--- @return string
function M.to_words_capitalized(words)
  return table.concat(
    vim.tbl_map(function(w)
      return w:sub(1, 1):upper() .. w:sub(2):lower()
    end, words),
    " "
  )
end

--- Simple operations (no tokenization needed) ---

--- Capitalize first letter
--- @param text string
--- @return string
function M.capitalize(text)
  if #text == 0 then
    return text
  end
  return text:sub(1, 1):upper() .. text:sub(2)
end

--- Convert to lowercase
--- @param text string
--- @return string
function M.to_lowercase(text)
  return text:lower()
end

--- Convert to uppercase
--- @param text string
--- @return string
function M.to_uppercase(text)
  return text:upper()
end

--- Invert case
--- @param text string
--- @return string
function M.invert_case(text)
  local result = ""
  for i = 1, #text do
    local char = text:sub(i, i)
    if char:match("%u") then
      result = result .. char:lower()
    elseif char:match("%l") then
      result = result .. char:upper()
    else
      result = result .. char
    end
  end
  return result
end

--- Get converter function by format name
--- @param format string
--- @return function|nil
function M.get_converter(format)
  local converters = {
    camelCase = M.to_camel_case,
    PascalCase = M.to_pascal_case,
    snake_case = M.to_snake_case,
    SCREAMING_SNAKE_CASE = M.to_screaming_snake_case,
    Capitalized_Snake_Case = M.to_capitalized_snake_case,
    ["kebab-case"] = M.to_kebab_case,
    ["KEBAB-UPPERCASE"] = M.to_kebab_uppercase,
    ["dot.case"] = M.to_dot_case,
    ["words lowercase"] = M.to_words_lowercase,
    ["First word capitalized"] = M.to_first_word_capitalized,
    ["Words Capitalized"] = M.to_words_capitalized,
  }
  return converters[format]
end

return M
