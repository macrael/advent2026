import day03
import gleam/list

// gleeunit test functions end in `_test`
pub fn hello_world_test() {
  let name = "Joe"
  let greeting = "Hello, " <> name <> "!"

  assert greeting == "Hello, Joe!"
}

const t11 =
  "#...#
.....
.....
.....
#...#"

const t12 =
  ".#..#
.....
.....
.#..#
....."

const t13 =
  ".....
.....
.##..
.##..
....."

const t14 =
  "#.###
.##.#
##.##
.#.#.
.##.#"

const t21 =
  "#..#
.##.
.##.
#..#"

const t22 =
  "#...#
.....
..#.#
.....
#.#.#"

const t23 =
  "#...#..
.......
..#...#
.......
#...#..
.......
..#...#"

const t24 =
  ".##..
.##.#
.....
#.##.
..##."

const t51 =
  "#.#.#
.....
#.#.#
.....
#.#.#"

const t30 =
  "#####
#####
#####
#####
#####"

// gleeunit test functions end in `_test`
pub fn day03() {
  let tests = [
    #(t11, 1),
    #(t12, 1),
    #(t13, 1),
    #(t14, 1),
    #(t21, 2),
    #(t22, 2),
    #(t23, 2),
    #(t24, 2),
    #(t51, 5),
    #(t30, 30),
  ]

  list.each(tests, fn(t) {
    echo "new test"
    let res = day03.safe_count_trees(t.0)
    assert res == Ok(t.1)
  })
}

const tr11 =
  "#...#
.....
.....
.....
#...#"

const tr12 =
  ".#...
....#
.....
#....
...#."

const tr13 =
  "..#..
.....
#...#
.....
..#.."

const tr14 =
  "....#..
.......
#......
.......
......#
.......
..#...."

const tr61 =
  "#..#..#
.......
.......
#..#..#
.......
.......
#..#..#"

const tr62 =
  "..#....
....#..
.#....#
...#...
#....#.
..#....
....#.."

const tr51 =
  "#.###
.##.#
##.##
.#.#.
.##.#"

const tr196 =
  "#######
#######
#######
#######
#######
#######
#######"

pub fn day03_rotate_test() {
  let tests = [
    #(tr11, 1),
    #(tr12, 1),
    #(tr13, 1),
    #(tr14, 1),
    #(tr51, 5),
    #(tr61, 6),
    #(tr62, 6),
    #(tr196, 196),
  ]

  list.each(tests, fn(t) {
    echo "new test"
    let res = day03.safe_count_trees(t.0)
    assert res == Ok(t.1)
  })
}
