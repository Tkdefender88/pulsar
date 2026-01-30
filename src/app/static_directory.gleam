import simplifile

pub fn static_directory() -> String {
  "./public"
}

pub fn copy_contents(
  from: String,
  dest: String,
) -> Result(Nil, simplifile.FileError) {
  let assert Ok(_) = simplifile.delete(dest)
  let assert Ok(_) = simplifile.copy(from, dest)
}
