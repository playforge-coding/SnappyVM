package("asmjit")
    set_homepage("https://asmjit.com/")
    set_description("AsmJit is a lightweight library for machine code generation written in C++ language.")
    set_license("zlib")

    add_urls("https://github.com/asmjit/asmjit.git")
    add_versions("2026.12.14", "c5e044a02494a0f01c2399940b7cd50e59880d67")

    if is_plat("linux", "bsd") then
        add_syslinks("pthread", "rt", "m")
    end

    add_deps("cmake")

    on_install("!iphoneos", function(package)
        if not package:config("shared") then
            package:add("defines", "ASMJIT_STATIC")
        end

        local configs = {
            "-DCMAKE_BUILD_TYPE=" .. (package:debug() and "Debug" or "Release"),
            "-DASMJIT_STATIC=" .. (package:config("shared") and "OFF" or "ON")
        }
        import("package.tools.cmake").install(package, configs)
    end)

    on_test(function(package)
        assert(package:check_cxxsnippets({
            test = [[
                #include <asmjit/ujit.h>
                void test() {
                    using namespace asmjit;
                    JitRuntime rt;
                    CodeHolder code;
                    code.init(rt.environment(), rt.cpu_features());
                    ujit::BackendCompiler cc(&code);
                    ujit::UniCompiler uc(&cc, rt.cpu_features(), CpuHints::kNone);
                }
            ]]
        }, {configs = {languages = "c++20"}}))
    end)
package_end()

add_rules("mode.debug", "mode.release")
add_rules("plugin.compile_commands.autoupdate", {outputdir = ".vscode", lsp = "clangd"})

add_requires("asmjit")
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
    add_packages("asmjit", "pugixml", "miniaudio")
    add_deps("base64")

target("snappyvm-cli")
    set_basename("snappyvm")
    set_kind("binary")
    set_languages("c++23")
    add_files("source/cli/*.cpp")
    add_packages("cli11", "boost_pfr")
    add_deps("snappyvm")
