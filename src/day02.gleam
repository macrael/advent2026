import gleam/dict
import gleam/list
import gleam/option.{None, Some}
import gleam/result
import gleam/set
import gleam/string
import simplifile

const rgb_string = "roygbv"

fn read_string_file(filename) -> Result(String, Nil) {
  let file_read = simplifile.read(filename)

  case file_read {
    Error(x) -> {
      echo "ERROR"
      echo x
      Error(Nil)
    }
    Ok(s) -> {
      Ok(string.trim(s))
    }
  }
}

pub fn day02_final() {
  let program = read_string_file("./src/day02_input.txt")

  let res =
    result.unwrap(program, "")
    |> program_distance

  echo res
}

pub fn day02_2_final() {
  let program = read_string_file("./src/day02_input.txt")

  let res =
    result.unwrap(program, "")
    |> program_max_distance

  echo res
}

type Waypointer {
  Waypointer(distance: Int, last_index: Int)
}

fn count_chars(s: String) -> dict.Dict(String, Int) {
  string.split(s, "")
  |> list.fold(dict.new(), fn(acc, c) {
    dict.upsert(acc, c, fn(x) {
      case x {
        Some(i) -> i + 1
        None -> 1
      }
    })
  })
}

fn discover_ideal_order(
  remaining: set.Set(String),
  last: String,
  forwards: Bool,
  so_far: String,
) -> String {
  echo "discover: " <> string.inspect(remaining) <> "   " <> last

  // "roygbvroygbvroygbv"
  // "vbgyorvbgyorvbgyor"

  let next_c =
    string.split_once(rgb_string, last)
    |> fn(sp) {
      case sp {
        Error(Nil) -> rgb_string
        Ok(#(a, b)) -> {
          case forwards {
            True -> b <> a
            False -> string.reverse(a) <> string.reverse(b)
          }
        }
      }
    }
    |> echo
    |> string.split("")
    |> list.find(set.contains(remaining, _))

  case next_c {
    Error(Nil) -> so_far
    Ok(s) ->
      discover_ideal_order(set.delete(remaining, s), s, False, so_far <> s)
  }
}

pub fn program_max_distance(program: String) -> Int {
  let counts = count_chars(program)
  echo counts

  let longest_order =
    discover_ideal_order(set.from_list(dict.keys(counts)), "<start>", True, "")

  let test_string =
    string.split(longest_order, "")
    |> list.fold("", fn(acc, s) {
      let count = case dict.get(counts, s) {
        Error(_) -> 0
        Ok(c) -> c
      }
      acc <> string.repeat(s, count)
    })

  echo test_string
  program_distance(test_string)
}

pub fn program_distance(program: String) -> Int {
  let rgb =
    string.split(rgb_string, "")
    |> list.index_fold(dict.new(), fn(acc, color, i) {
      dict.insert(acc, color, i)
    })

  let way =
    string.split(program, "")
    |> list.fold(Waypointer(0, 0), fn(acc, target) {
      let loc = result.unwrap(dict.get(rgb, target), -100_000)

      // obbvb    r o yg b vroyg b v royg b vroy
      let dist = case loc - acc.last_index {
        x if x > 0 -> x
        x -> dict.size(rgb) + x
      }

      Waypointer(acc.distance + dist, loc)
    })

  way.distance
}
