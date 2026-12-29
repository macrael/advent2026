import day08

pub fn day08_1() {
  assert day08.find_in_password("abcde", 60, 8) == "dceacbed"
}

pub fn day08_2() {
  // assert day08.find_in_password1("abcde", 60, 8) == "dceacbed"

  // debcaacc
  // edebcaac

  assert day08.find_in_password1("abcde", 100_000_000_000_060, 8) == "edebcaac"
}
