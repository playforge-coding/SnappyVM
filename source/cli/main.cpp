#include <CLI/CLI.hpp>
#include <array>
#include <boost/pfr.hpp>
#include <cstddef>
#include <fstream>
#include <iostream>
#include <sstream>
#include <string>
#include <string_view>
#include <vector>

import parse;

constexpr std::array project_fields = {
    std::string_view{"name"},
    std::string_view{"app"},
    std::string_view{"notes"},
    std::string_view{"version"},
    std::string_view{"remixId"},
    std::string_view{"thumbnail"}
};
static_assert(project_fields.size() == boost::pfr::tuple_size_v<Project>);

template <typename T>
void print_field(const T& val) {
  if constexpr (std::is_same_v<T, std::vector<std::byte>>) {
    std::cout << "<binary: " << val.size() << " bytes>\n";
  } else {
    std::cout << val << '\n';
  }
}

int main(int argc, char** argv) {
  CLI::App app{
      "Experimental virtual machine for the Snap! programming language."};
  argv = app.ensure_utf8(argv);

  std::string project = "default";
  std::string data = "default";
  app.add_option("project", project, "The project file to run.");

  CLI::App* parse =
      app.add_subcommand("parse", "Extract various data from a project file.");

  parse->add_option("project", project, "The project file to parse.")->required();
  parse->add_option("data", data, "The data to extract from the project.")
       ->required()
       ->check(CLI::IsMember(project_fields));

  parse->callback([&]() {
    std::ifstream file(project);
    if (!file) {
      std::cerr << "Failed to open project file: " << project << '\n';
      return;
    }

    std::ostringstream buffer;
    buffer << file.rdbuf();

    auto info = getProject(buffer.str());
    if (!info) {
      std::cerr << "Failed to parse XML in project file: " << project << '\n';
      return;
    }

    boost::pfr::for_each_field(*info, [&](const auto& value, std::size_t idx) {
      if (project_fields[idx] == data) {
        print_field(value);
      }
    });
  });

  CLI11_PARSE(app, argc, argv);
  return 0;
}
