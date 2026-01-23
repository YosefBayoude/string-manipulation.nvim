if vim.g.loaded_string_manipulation then
  return
end
vim.g.loaded_string_manipulation = true

-- String Manipulation Commands
vim.api.nvim_create_user_command("StringSwitchCase", function()
  require("string-manipulation").switch_case_menu()
end, {
  range = true,
  desc = "Open string manipulation picker",
})

vim.api.nvim_create_user_command("StringConvertTo", function(opts)
  require("string-manipulation").convert_to(opts.args)
end, {
  range = true,
  nargs = 1,
  desc = "Convert to specific format (e.g., snake_case, camelCase)",
})

vim.api.nvim_create_user_command("StringToggle", function(opts)
  local formats = vim.split(opts.args, " ")
  if #formats ~= 2 then
    vim.notify("StringToggle requires two format arguments", vim.log.levels.ERROR)
    return
  end
  require("string-manipulation").toggle(formats[1], formats[2])
end, {
  range = true,
  nargs = "+",
  desc = "Toggle between two formats (e.g., camelCase snake_case)",
})

vim.api.nvim_create_user_command("StringUppercase", function()
  require("string-manipulation").simple_convert("uppercase")
end, {
  range = true,
  desc = "Convert to UPPERCASE",
})

vim.api.nvim_create_user_command("StringLowercase", function()
  require("string-manipulation").simple_convert("lowercase")
end, {
  range = true,
  desc = "Convert to lowercase",
})

vim.api.nvim_create_user_command("StringCapitalize", function()
  require("string-manipulation").simple_convert("capitalize")
end, {
  range = true,
  desc = "Capitalize first letter",
})

vim.api.nvim_create_user_command("StringInvertCase", function()
  require("string-manipulation").simple_convert("invert")
end, {
  range = true,
  desc = "Invert case",
})
