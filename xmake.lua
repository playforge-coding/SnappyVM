package("sljit")
    add_urls("https://github.com/zherczeg/sljit.git")
    add_versions("2026.12.16", "bd32d55e40200a865bb5c6892d1f192a60bcff50")

    on_install(function (package)
        io.writefile("xmake.lua", [[
            add_rules("mode.debug", "mode.release")
            target("sljit")
                set_kind("$(kind)")
                add_files("sljit_src/sljitLir.c")
                add_includedirs("sljit_src", {public = true})
                add_headerfiles("sljit_src/*.h")
                if is_plat("linux", "bsd") then
                    add_syslinks("pthread", "m")
                end
        ]])
        import("package.tools.xmake").install(package)
    end)

    on_test(function (package)
        assert(package:has_cfuncs("sljit_create_compiler", {includes = "sljitLir.h"}))
    end)
package_end()

add_rules("mode.debug", "mode.release")
add_rules("plugin.compile_commands.autoupdate", {outputdir = ".vscode", lsp = "clangd"})

add_requires("sljit")
add_requires("pugixml 1.16")
add_requires("miniaudio 0.11.26")
add_requires("cli11 2.7.2")
add_requires("boost_pfr 2.2.0")

set_toolchains("clang")

target("base64")
    set_kind("static")
    set_languages("c17")
    add_files("vendor/base64/base64.c")
    add_includedirs("vendor/base64", {public = true})

target("snappyvm")
    set_kind("static")
    set_languages("c++23")
    add_files("source/lib/*.cppm", {public = true})
    add_packages("sljit", "pugixml", "miniaudio")
    add_deps("base64")

target("snappyvm-cli")
    set_basename("snappyvm")
    set_kind("binary")
    set_languages("c++23")
    add_files("source/cli/*.cpp")
    add_packages("cli11", "boost_pfr")
    add_deps("snappyvm")
