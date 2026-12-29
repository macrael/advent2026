import day07
import gleam/list

const test_in =
  "A is at 10606,13707
B is +17,-161 from A
C is -91,+60 from D
E is at 10379,13888
G is +0,-0 from H
SHOVEL is between F and C
F is at 9960,13817
D is between E and B"

const my_test_in =
  "A is at 10606,13707
B is +17,-161 from A
C is -91,+60 from D
E is at 10379,13888
G is +0,-0 from H
A is +1,-0 from H
SHOVEL is between F and C
F is at 9960,13817
D is between E and B
E is between D and X
MA is at 1,1
MB is between MA and MC
MC is between MB and MD
MD is between MC and ME
ME is +0,100 from MA"

const my_lol_test_in =
  "MA is at 1,1
MB is between MA and MC   --- kinda get MAMB, MAMC, "MBMC"
MC is between MB and MD     ----- "MBMC", MBMD, MCMD
MD is +0,100 from MA
X is 0,0 from MB"

const test__in = #(my_lol_test_in, #(1, -25))

const my_lol_test_in =
  "MA is at 1,1
MB is between MA and MC   --- kinda get MAMB, MAMC, "MBMC"
MC is between MB and MD     ----- "MBMC", MBMD, MCMD
MD is between MC and ME
ME is +0,100 from MA
X is 0,0 from MB"


// mb = (ma + mc) / 2
// mc = (mb  + (ma +100)) / 2

// mc = ((1 + mc) / 2 + (1 + 100)) / 2
// mc = ((1 + mc) / 2 + 101) / 2
// 2mc = (1 + mc) / 2 + 101
// 4mc = (1 + mc) + 202
// 3mc = 203
// mc = 203 / 3

const my_lol_from_between_in =
  "MA is at 1,1
MA is between MB and MC
MC is 0,50 from MB    --MBMC
X is 0,0 from MB"

const test_from_between_in = #(my_lol_from_between_in, #(1, -25))

const my_a_from_between_in =
  "MA is at 1,1
MA is between MB and MC
MA is 0,50 from MB
X is 0,0 from MB"

const test_a_from_between_in = #(my_a_from_between_in, #(1, -49))

// 1 = (MB + MC) / 2
// MC = MB + 50 

// 1 = (MB + MB + 50) / 2
// 2 = 2MB + 50
// -24 = MB

const my_lol_test_in_from =
  "B is +0,10 from A
C is +0,12 from B
B is +0,20 from D
A is at 1,1"

const test_from_between_in_from = #(my_lol_test_in_from, #(1, -25))

pub fn day07_1() {
  assert day07.find_shovel(test_in) == Ok(#(10_185, 13_797))
}

pub fn day07_2_test() {
  list.each(
    [test__in, test_from_between_in, test_from_between_in, test__in],
    fn(t) {
      echo "TESTING TIME"
      assert day07.find_shovel(t.0) == Ok(t.1)
    },
  )
}
