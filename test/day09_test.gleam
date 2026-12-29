import day09

const test1 =
  "...#..
......
F...F.
L..7..
......
...#.."

const fin1 =
  "F-7#F7
L.....
F..JF.
L..7..
F.....
L-J#LJ"

const test2 =
  "..........
.|.F..|...
..|....-..
...L.F-..J
L...#...-.
.....-...|
..7#L..|..
|.........
..||..-.-.
.........."

const fin2 =
  "F7F-.....7
|||F..|L..
..||FJL-..
...LJF-..J
L..7#L..-7
F..JF-.F7|
|F7#L..|||
|||F...JLJ
||||..---7
LJLJL----J"

const testdone =
  "F-7
|#|
L-J"

pub fn day09_1() {
  assert day09.deduce_traces(test1) == fin1
  assert day09.deduce_traces(test2) == fin2
  assert day09.deduce_traces(testdone) == testdone
}

pub fn day09_1_cost() {
  assert day09.deduce_and_cost(testdone) == 50_104
  assert day09.deduce_and_cost(test1) == 290_521
  assert day09.deduce_and_cost(test2) == 1_853_455
}
