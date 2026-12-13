return {
  "3rd/image.nvim",
  event = "VeryLazy",
  opts = {
    backend = "kitty",        -- Ghostty supports Kitty graphics protocol
    processor = "magick_cli", -- Use ImageMagick for processing
    integrations = {
      markdown = {
        enabled = true,
        clear_in_insert_mode = false,
        download_remote_images = true,
        only_render_image_at_cursor = false,
      },
    },
    max_width = nil,   -- auto-scale to window width
    max_height = nil,
    kitty_method = "normal",
  },
}
