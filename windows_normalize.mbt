///|
fn split_windows_root(path : String) -> (String, StringView) {
  if has_drive_prefix(path) {
    let end = if path[2:].has_prefix("/") { 3 } else { 2 }
    return (path[:end].to_owned(), path[end:])
  }
  if path.has_prefix("//./") || path.has_prefix("//?/") {
    return (path[:4].to_owned(), path[4:])
  }
  if path.has_prefix("//") &&
    path[2:].split_once("/") is Some((server, rest)) &&
    !server.is_empty() {
    let rest = rest.trim_start(chars="/")
    let (share, tail) = rest.split_once("/").unwrap_or((rest, ""))
    if !share.is_empty() {
      return ("//\{server}/\{share}/", tail)
    }
  }
  if path.has_prefix("/") {
    ("/", path[1:])
  } else {
    ("", path[:])
  }
}

///|
fn normalize_windows_input(input : String) -> String {
  let path = input.replace_all(old="\\", new="/")
  let (prefix, tail) = split_windows_root(path)
  let rooted = prefix.has_suffix("/")
  let body = normalize_components(tail.to_owned(), rooted)
  let body = if body.is_empty() && !rooted { "." } else { body }
  let trailing = if !body.is_empty() && path.has_suffix("/") { "/" } else { "" }
  // A relative input must not acquire a drive prefix through dot folding.
  // The Win32 guard also checks colons in raw components removed by folding.
  if prefix.is_empty() &&
    (has_drive_prefix(body) || path.has_suffix(":") || path.contains(":/")) {
    "./" + body + trailing
  } else {
    prefix + body + trailing
  }
}
