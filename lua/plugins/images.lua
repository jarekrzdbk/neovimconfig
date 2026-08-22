return {
    "3rd/image.nvim",
    lazy = false,
    build = false,
    opts = function()
        vim.treesitter.language.register("markdown", "cmp_docs")

        local cache_directory = vim.fn.stdpath("cache") .. "/texlab-symbols"

        local function resolve_image(document_path, image_path, fallback)
            if not vim.startswith(image_path, "data:image") then
                return fallback(document_path, image_path)
            end

            -- Texlab appends a Markdown size hint after the base64 payload.
            -- image.nvim supports data URIs, but its decoder expects the payload
            -- itself, without Texlab's `|width=48,height=48` suffix.
            local encoded = image_path:match("^data:image/[%w%+]+;base64,([^|]+)")
            if not encoded then
                return nil
            end

            local ok, decoded = pcall(vim.base64.decode, encoded)
            if not ok then
                return nil
            end

            vim.fn.mkdir(cache_directory, "p")
            local path = cache_directory .. "/" .. vim.fn.sha256(encoded) .. ".png"
            if not vim.uv.fs_stat(path) then
                local file = io.open(path, "wb")
                if not file then
                    return nil
                end
                file:write(decoded)
                file:close()
            end

            return path
        end

        return {
            backend = "sixel",
            processor = "magick_cli",
            integrations = {
                markdown = {
                    enabled = true,
                    clear_in_insert_mode = false,
                    download_remote_images = true,
                    floating_windows = true,
                    filetypes = { "markdown", "cmp_docs" },
                    resolve_image_path = resolve_image,
                },
            },
            max_width = 20,
            max_height = 10,
        }
    end,
}
