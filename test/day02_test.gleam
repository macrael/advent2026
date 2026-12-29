import day02
import gleam/list

// gleeunit test functions end in `_test`
pub fn day_two() {
  let tests = [
    #("obbvb", 16),
    #("roygbv", 11),
    #("vbgyor", 30),
    #("vvvvvv", 35),
  ]

  list.each(tests, fn(t) {
    let result = day02.program_distance(t.0)
    assert result == t.1
  })
}

pub fn day_two_2() {
  let tests = [
    #("rybryb", 32),
    #("vrvbvg", 33),
    #("groovyyoyo", 55),
    #("roygbvroygbvroygbv", 103),
  ]

  list.each(tests, fn(t) {
    let result = day02.program_max_distance(t.0)
    assert result == t.1
  })
}
