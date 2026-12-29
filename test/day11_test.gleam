import day11
import gleam/erlang/atom
import gleam/list

const test_program =
  "acc = acc + 48 if acc < 460
acc = 1538 - acc
acc = 2109 - acc if acc > 1055
acc = acc + 513
acc = acc + -8 if acc > 1554
acc = 3937 - acc
acc = 4773 - acc if acc > 2385
acc = acc + 1 if acc > 2380
acc = 4765 - acc if acc < 2382
acc = acc + -1 if acc < 2384
acc = 4769 - acc if acc < 2385
acc = acc + -359"

pub fn program_1() {
  assert day11.run_program(test_program, 2026) == Ok(3545)
}

pub fn program_2_test() {
  assert day11.reverse_program(test_program, 2026) == Ok(40)
}

pub fn lasts() {
  let prog =
    "acc = acc + -1 if acc < 2384
acc = 4769 - acc if acc < 2385
acc = acc + -359"

  let ins = [2384, 2385]

  assert ins
    |> list.map(day11.run_program(prog, _))
    |> list.all(fn(i) { i == Ok(2026) })
}

const speed_program =
  "acc = -59369131 - acc if acc < -29684565
acc = 477862656 - acc
acc = acc + 317
acc = 477864400 - acc
acc = acc + 53391323 if acc > 365795300
acc = 531256563 - acc if acc > 265628281
acc = 235945143 - acc if acc > 117972571
acc = 88289124 - acc
acc = acc + 4958635 if acc > 3894945
acc = acc + -75955673 if acc > 46386588
acc = 17291777 - acc if acc > 8645888
acc = -21036725 - acc
acc = -21035891 - acc if acc < -10517945
acc = acc + 442
acc = -1869954 - acc
acc = -1869569 - acc if acc < -934784
acc = acc + 354367 if acc > -739902
acc = acc + -694
acc = acc + -1083352 if acc < 3617127
acc = acc + 109
acc = acc + -5492882 if acc > 3475873
acc = acc + 192510 if acc > -81457
acc = acc + -158
acc = acc + -2840976 if acc > 846431
acc = acc + 1432868 if acc < -582371
acc = acc + -10141 if acc < 190983
acc = 263760 - acc
acc = acc + 6862 if acc > 167716
acc = 270735 - acc
acc = 270761 - acc if acc > 135380
acc = acc + -79892 if acc < -434094
acc = acc + 38003 if acc > -669933
acc = -502793 - acc
acc = acc + 51541 if acc > -62365
acc = -451497 - acc if acc < -225748
acc = -663 - acc
acc = acc + 10488 if acc > 40242
acc = 10457 - acc
acc = 10683 - acc if acc < 5342
acc = acc + -4821 if acc < 121799
acc = 235380 - acc
acc = acc + 2959 if acc > 143557
acc = 238247 - acc
acc = 239095 - acc if acc > 119547
acc = acc + -59279 if acc > 59967
acc = acc + 4240 if acc > 28669
acc = acc + -222
acc = acc + 1456 if acc > 20926
acc = 65949 - acc if acc > 32974
acc = acc + -360
acc = 32461 - acc if acc > 16230
acc = 15978 - acc
acc = acc + 309
acc = 16236 - acc
acc = acc + -595
acc = 14801 - acc
acc = 14817 - acc if acc > 7408
acc = acc + -422
acc = 5563 - acc
acc = acc + -959
acc = 2642 - acc
acc = acc + -4096 if acc > 928
acc = acc + 659
acc = -91 - acc
acc = 739 - acc if acc < 370
acc = acc + 726
acc = 3897 - acc
acc = acc + 178
acc = 3519 - acc
acc = 3127 - acc if acc > 1563
acc = acc + -280
acc = 1454 - acc
acc = acc + 525
acc = 2415 - acc if acc > 1207
acc = 2873 - acc
acc = 3843 - acc if acc > 1921
acc = acc + 405
acc = 3414 - acc
acc = acc + -488
acc = 1578 - acc
acc = acc + -320
acc = acc + 128 if acc < 531
acc = acc + -64 if acc > 594
acc = acc + 32 if acc < 563
acc = 1157 - acc if acc > 578
acc = 706 - acc
acc = acc + -894
acc = -1891 - acc
acc = acc + 415
acc = -2015 - acc
acc = acc + 8 if acc < -1297
acc = acc + -943
acc = -4032 - acc
acc = acc + 907
acc = -1377 - acc
acc = acc + 874
acc = acc + -4 if acc > 385
acc = acc + 2 if acc < 384
acc = 1381 - acc
acc = acc + 246
acc = 1699 - acc
acc = 913 - acc if acc < 457
acc = acc + 652
acc = 1817 - acc
acc = acc + 831
acc = 3565 - acc"

pub fn speed_test_() {
  #(atom.create("timeout"), 600, fn() {
    assert day11.reverse_program(speed_program, 2026) == Ok(1_074_463_034)
  })
}
// 178 vs 98 vs 167, stop shoving memory around
