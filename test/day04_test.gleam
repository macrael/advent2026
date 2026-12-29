import day04
import gleam/list
import gleam/string

const test_input =
  "rgbrgbrgbr
?rv
o??v???y
??bg?v??
??b?????
???"

const expecteds = [3, 2, 5, 4, 1, 1]

const my_tests = [#("?bg?v??", 4)]

pub fn pattern_matches() {
  assert day04.pattern_matches("rgb", "rgbrgbrgbr")
  assert day04.pattern_matches("rgbd", "rgbrgbrgbr") == False
  assert day04.pattern_matches("vr", "?rv")
  assert day04.pattern_matches("oxyvx", "o??v???y")
}

pub fn day04_1() {
  let tests = string.split(test_input, "\n")

  assert list.length(tests) == list.length(expecteds)

  list.zip(tests, expecteds)
  |> list.append(my_tests)
  |> list.each(fn(t) {
    echo t.0
    assert day04.min_reprint_instructions(t.0) == t.1
  })

  assert day04.sum_matches(test_input) == 16
}

const second_in =
  "rro??
?g
?g???
??r?????
??g?
??
yy?v?o
???v
b?g??
?y??v?or
????r?o
??
?????
?r??v?r"

pub fn day04_2() {
  let long_in = day04.concat_input(second_in)

  echo long_in
  assert day04.min_reprint_instructions(long_in) == 16
}
