module;
#include <base64.h>
#include <optional>
#include <pugixml.hpp>
#include <string>
#include <vector>

export module parse;

export struct Project {
  std::string name;
  std::string app;
  std::string notes;
  int version;
  int remixId;
  std::vector<std::byte> thumbnail;
};

std::vector<std::byte> decodeBase64DataUri(std::string_view input) {
  if (auto pos = input.find(";base64,"); pos != std::string_view::npos) {
    input.remove_prefix(pos + 8);
  }

  if (input.empty()) {
    return {};
  }

  const auto in_len = static_cast<unsigned int>(input.size());
  std::vector<std::byte> out(b64d_size(in_len));

  const unsigned int out_len =
      b64_decode(reinterpret_cast<const unsigned char *>(input.data()), in_len,
                 reinterpret_cast<unsigned char *>(out.data()));

  out.resize(out_len);
  return out;
}

std::string normalizeNewlines(std::string_view input) {
  std::string out;
  out.reserve(input.size());
  for (std::size_t i = 0; i < input.size(); ++i) {
    if (input[i] == '\r') {
      out.push_back('\n');
      if (i + 1 < input.size() && input[i + 1] == '\n') {
        ++i;
      }
    } else {
      out.push_back(input[i]);
    }
  }
  return out;
}

export std::optional<Project> getProject(const std::string &projectXml) {
  pugi::xml_document doc;
  if (!doc.load_string(projectXml.c_str())) {
    return std::nullopt;
  }

  Project info;
  auto root = doc.child("snapdata").child("project");
  info.name = root.attribute("name").value();
  info.app = root.attribute("app").value();
  info.notes = normalizeNewlines(root.child_value("notes"));
  info.remixId = root.parent().attribute("remixID").as_int();
  info.version = root.attribute("version").as_int();
  info.thumbnail = decodeBase64DataUri(root.child_value("thumbnail"));

  return info;
}
