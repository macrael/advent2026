import day05
import gleam/list

const test_input = "[9] [*9] [/2] [1->9] [oct] [bksp]"

const tests = [
  #("[9][oct][bksp]", 1),
  #("[9][/2][/2]", 2),
  #("[9][/2]", 4),
  #("[9][oct][oct]", 13),
  #("[9][*9][1->9]", 89),
  #("[9][9][/2]", 49),
]

pub fn day_05_1() {
  list.each(tests, fn(t) {
    echo t
    assert day05.execute_cmd_string(t.0) == Ok(t.1)
  })

  assert day05.find_reachable_numbers(test_input) == Ok(4268)
}

pub fn day_05_2() {
  list.each(tests, fn(t) {
    echo t
    assert day05.execute_cmd_string(t.0) == Ok(t.1)
  })

  assert day05.find_reachable_numbers2(test_input) == Ok(35_332_647)
}
