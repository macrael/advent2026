import day01

// gleeunit test functions end in `_test`
pub fn day_one() {

  let testnums = [57,57,55,57,76,78,57,45,43,78,43,76,43,78,57,45,57,76,43,43,76,]

  let result = day01.day01(testnums)
  
  assert result == 186276
}
