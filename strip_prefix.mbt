///|
/// Return the relative suffix after a matching path prefix. A verbatim suffix
/// must survive ordinary relative-path normalization unchanged.
pub fn Path::strip_prefix(self : Path, base : Path) -> Path? {
  let same_root = match (self.root, base.root) {
    (Drive(a), Drive(b)) | (DriveRelative(a), DriveRelative(b)) =>
      a.equal_ignore_ascii_case(b)
    (Verbatim(a, has_separator=x), Verbatim(b, has_separator=y)) =>
      x == y &&
      (
        a == b ||
        (a.length() == 2 && has_drive_prefix(a) && a.equal_ignore_ascii_case(b))
      )
    (a, b) => a == b
  }
  guard same_root else { return None }
  let prefix = base.relative
  guard self.relative != prefix else {
    return Some({ root: Relative, relative: "", })
  }
  let prefix = {
    guard !prefix.is_empty() && !prefix.has_suffix("/") else { prefix }
    prefix + "/"
  }
  let suffix = self.relative.strip_prefix(prefix)
  guard suffix is Some(rest) && !rest.is_empty() else { return None }
  let relative = rest.to_owned()
  if self.root is Verbatim(_, ..) {
    let result = Path::from_parts(Relative, relative)
    guard result.relative == relative else { return None }
    Some(result)
  } else {
    Some({ root: Relative, relative, })
  }
}
