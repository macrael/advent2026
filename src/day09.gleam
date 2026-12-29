import gleam/io
import gleam/list
import gleam/result
import gleam/string
import glearray

import util

type CircuitBoard =
  glearray.Array(glearray.Array(Trace))

type Trace {
  Obstruction
  Damaged
  UpDown
  LeftRight
  DownRight
  DownLeft
  UpRight
  UpLeft

  Wall
}

fn parse_traces(input: String) -> CircuitBoard {
  string.split(input, "\n")
  |> list.map(fn(line) {
    string.split(line, "")
    |> list.map(fn(char) {
      case char {
        "#" -> Obstruction
        "." -> Damaged
        "|" -> UpDown
        "-" -> LeftRight
        "F" -> DownRight
        "7" -> DownLeft
        "L" -> UpRight
        "J" -> UpLeft

        _ -> panic
      }
    })
    |> glearray.from_list()
    // |> echo
  })
  |> glearray.from_list()
}

type Neighbors {
  Neighbors(this: Trace, up: Trace, right: Trace, down: Trace, left: Trace)
}

fn get_coord(board: CircuitBoard, row: Int, col: Int) -> Trace {
  glearray.get(board, row)
  |> result.try(glearray.get(_, col))
  |> result.unwrap(Wall)
}

fn get_neighbors(board: CircuitBoard, row: Int, col: Int) -> Neighbors {
  let this = get_coord(board, row, col)
  let up = get_coord(board, row - 1, col)
  let down = get_coord(board, row + 1, col)
  let left = get_coord(board, row, col - 1)
  let right = get_coord(board, row, col + 1)

  Neighbors(this:, up:, right:, down:, left:)
}

fn to_lists(board: CircuitBoard) -> List(List(Trace)) {
  glearray.to_list(board)
  |> list.map(glearray.to_list)
}

fn to_arrays(lists: List(List(Trace))) -> CircuitBoard {
  lists
  |> list.map(glearray.from_list)
  |> glearray.from_list
}

fn to_string(board: CircuitBoard) -> String {
  board
  |> to_lists
  |> list.map(fn(row) {
    list.map(row, fn(trace) {
      case trace {
        Obstruction -> "#"
        Damaged -> "."
        UpDown -> "|"
        LeftRight -> "-"
        DownRight -> "F"
        DownLeft -> "7"
        UpRight -> "L"
        UpLeft -> "J"
        Wall -> "X"
      }
    })
    |> string.join("")
  })
  |> string.join("\n")
}

// main logic

type Possible {
  Yes
  No
  Unknown
}

fn valid_trace_with_neighbors(n: Neighbors) -> Trace {
  // CANT UP Obstruction | Wall | LeftRight | UpRight | UpLeft -> False
  // MUST UP UpDown | DownRight | DownLeft -> True

  let can_up = case n.up {
    Obstruction | Wall | LeftRight | UpRight | UpLeft -> No
    UpDown | DownRight | DownLeft -> Yes
    Damaged -> Unknown
  }

  let can_right = case n.right {
    Obstruction | Wall | UpRight | UpDown | DownRight -> No
    LeftRight | UpLeft | DownLeft -> Yes
    Damaged -> Unknown
  }

  let can_down = case n.down {
    Obstruction | Wall | LeftRight | DownRight | DownLeft -> No
    UpDown | UpRight | UpLeft -> Yes
    Damaged -> Unknown
  }

  let can_left = case n.left {
    Obstruction | Wall | UpLeft | UpDown | DownLeft -> No
    DownRight | LeftRight | UpRight -> Yes
    Damaged -> Unknown
  }

  case can_up, can_right, can_down, can_left {
    No, No, No, No
    | No, No, No, Yes
    | No, No, Yes, No
    | No, Yes, No, No
    | Yes, No, No, No
    -> panic

    Yes, Yes, Yes, Yes
    | Yes, Yes, Yes, No
    | Yes, Yes, No, Yes
    | Yes, No, Yes, Yes
    | No, Yes, Yes, Yes
    -> panic

    Yes, Yes, _, _ -> UpRight
    _, _, No, No -> UpRight

    Yes, _, Yes, _ -> UpDown
    _, No, _, No -> UpDown

    Yes, _, _, Yes -> UpLeft
    _, No, No, _ -> UpLeft

    _, Yes, Yes, _ -> DownRight
    No, _, _, No -> DownRight

    _, Yes, _, Yes -> LeftRight
    No, _, No, _ -> LeftRight

    _, _, Yes, Yes -> DownLeft
    No, No, _, _ -> DownLeft

    _, _, _, _ -> Damaged
    // Really "unkown"
  }
}

fn deduct_until(board: CircuitBoard) {
  let new_board = deduction_pass(board)
  io.print(to_string(new_board))
  io.print("\n\n")
  case board == new_board {
    False -> deduct_until(new_board)
    True -> new_board
  }
}

fn deduction_pass(board: CircuitBoard) -> CircuitBoard {
  board
  |> to_lists
  |> list.index_map(fn(row, rowi) {
    list.index_map(row, fn(col, coli) {
      case col {
        Damaged -> {
          let n = get_neighbors(board, rowi, coli)

          valid_trace_with_neighbors(n)
          // only need to do logic if damaged
        }

        _ -> col
      }
    })
  })
  |> to_arrays
}

fn cost(board: CircuitBoard) -> Int {
  // echo "CHECKING BOARD"
  board
  |> to_lists
  |> list.index_fold(0, fn(rowcc, row, rowi) {
    list.index_fold(row, rowcc, fn(colcc, trace, coli) {
      let base = case trace {
        UpDown -> 2
        LeftRight -> 3
        DownRight -> 5
        DownLeft -> 7
        UpRight -> 11
        UpLeft -> 13

        _ -> 0
      }

      let p_factor = 1 + rowi + 1000 * coli

      let c = base * p_factor

      // echo "COST "
      //   <> int.to_string(rowi)
      //   <> ", "
      //   <> int.to_string(coli)
      //   <> ": "
      //   <> int.to_string(c)

      colcc + c
    })
  })
}

fn parse_and_deduce(input: String) -> CircuitBoard {
  parse_traces(input)
  |> deduct_until()
}

pub fn day09_1() -> Result(Int, Nil) {
  util.read_string_file("./src/day09.txt")
  |> result.map(deduce_and_cost)
}

pub fn deduce_traces(input: String) -> String {
  parse_and_deduce(input)
  |> to_string
}

pub fn deduce_and_cost(input: String) -> Int {
  parse_and_deduce(input)
  |> cost
}
