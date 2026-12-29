import gleam/dict
import gleam/list
import gleam/result
import gleam/string
import simplifile

pub fn day04_1() {
  case simplifile.read(from: "./src/day04.txt") {
    Ok(content) -> {
      echo "READ THAT FILE" <> content
      let input = string.trim(content)
      echo input
      Ok(sum_matches(input))
    }
    Error(_reason) -> Error(Nil)
  }
}

pub fn day04_2() {
  case simplifile.read(from: "./src/day04.txt") {
    Ok(content) -> {
      echo "READ THAT FILE" <> content
      let input = string.trim(content)
      echo input
      Ok(min_reprint_instructions(concat_input(input)))
    }
    Error(_reason) -> Error(Nil)
  }
}

pub fn concat_input(full_in: String) -> String {
  full_in
  |> string.split("\n")
  |> list.fold("", fn(acc, s) { acc <> s })
}

pub fn sum_matches(full_in: String) -> Int {
  full_in
  |> string.split("\n")
  |> list.map(min_reprint_instructions)
  |> list.fold(0, fn(acc, i) { acc + i })
}

pub fn pattern_matches(input: String, line: String) -> Bool {
  let in_list = string.split(input, "")
  let line_list = string.split(line, "")

  let factor = string.length(line) / string.length(input) + 1

  in_list
  |> list.repeat(factor)
  |> list.flatten()
  |> list.zip(line_list)
  |> list.all(fn(tu) {
    case tu.0, tu.1 {
      "?", _ -> True
      _, "?" -> True
      a, b -> a == b
    }
  })
}

// rgbrgbrgbr
// ?rv
// o??v???y
// ??bg?v??
// ??b?????
// ???

pub fn min_reprint_instructions(barcode: String) -> Int {
  // what can we do
  // min is number of different characters
  // for each length, can we construct a valid string
  // for each length, each character slots into % , if there's a conflict then it's invalid

  // get a list of characters and their position

  let characters =
    barcode
    |> string.split("")
    |> list.index_map(fn(c, i) { #(c, i) })
    |> list.filter(fn(cc) { cc.0 != "?" })

  echo characters

  list.repeat(0, string.length(barcode))
  |> list.index_map(fn(_, i) { i + 1 })
  |> list.find(fn(len) {
    // echo len
    // ok for given length, we mod all the characters in our list by that, see if they all line up
    list.group(characters, fn(c) { c.1 % len })
    // |> echo
    |> dict.to_list
    |> list.all(fn(group) {
      let first = result.unwrap(list.first(group.1), #("x", -1)).0
      list.all(group.1, fn(cc) { cc.0 == first })
    })
  })
  |> result.unwrap(-1)
  |> echo
}
