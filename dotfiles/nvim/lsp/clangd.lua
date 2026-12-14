return {
    cmd = {
        "clangd"
    },
    root_markers = {
        '.editorconfig',
        '.clang-format',
        '.clangd',
        'meson.build',
        'Makefile',
        'compile_commands.json',
    },
    filetypes = {
        "c",
        "cpp",
    },
}
