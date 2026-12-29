import gleam/result
import gleam/string
import simplifile

pub fn read_string_file(filename) -> Result(String, Nil) {
  simplifile.read(filename)
  |> result.map(string.trim)
  |> result.replace_error(Nil)
}
