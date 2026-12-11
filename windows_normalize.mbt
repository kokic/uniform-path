///|
fn split_windows_root(path : String) -> (String, StringView) {
  guard !has_drive_prefix(path) else {
    let end = if path[2:].has_prefix("/") { 3 } else { 2 }
    return (path[:end].to_owned(), path[end:])
  }
  guard path.has_prefix("/") else { return ("", path[:]) }
  let slash_root = ("/", path[1:])
  guard path.has_prefix("//") else { return slash_root }
  let has_namespace_prefix = path.has_prefix("//./") || path.has_prefix("//?/")
  guard !has_namespace_prefix else { return (path[:4].to_owned(), path[4:]) }
  let parts = path[2:].split_once("/")
  guard parts is Some((server, rest)) && !server.is_empty() else {
    return slash_root
  }
  let rest = rest.trim_start(chars="/")
  guard !rest.is_empty() else { return slash_root }
  let (share, tail) = rest.split_once("/").unwrap_or((rest, ""))
  ("//\{server}/\{share}/", tail)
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
  let protect_colon = prefix.is_empty() &&
    (has_drive_prefix(body) || path.has_suffix(":") || path.contains(":/"))
  let prefix = if protect_colon { "./" } else { prefix }
  prefix + body + trailing
}
