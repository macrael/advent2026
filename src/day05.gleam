import gleam/int
import gleam/list
import gleam/option
import gleam/regexp
import gleam/result
import gleam/set
import gleam/string

const puzzle_input = "[*7] [*8] [bksp] [0->1] [1->9] [oct] [8] [/2] [9]"

pub fn day05_1() {
  find_reachable_numbers(puzzle_input)
}

pub fn day05_2() {
  find_reachable_numbers2(puzzle_input)
}

type Command {
  Append(Int)
  Mult(Int)
  Div(Int)
  Replace(Int, Int)
  Oct
  Bksp
}

fn parse_input(in: String) -> Result(List(Command), Nil) {
  let cmd_regex = regexp.from_string("\\[([^\\]]+)\\]")
  case cmd_regex {
    Error(_) -> Error(Nil)
    Ok(reg) -> {
      let inners =
        regexp.scan(reg, in)
        |> list.map(fn(match) { list.first(match.submatches) })
        |> result.all()
      case inners {
        Error(_) -> Error(Nil)
        Ok(subs) -> {
          list.map(subs, fn(st) {
            let has_arrow = string.contains(option.unwrap(st, ""), "->")
            case st {
              option.Some("bksp") -> Ok(Bksp)
              option.Some("oct") -> Ok(Oct)
              option.Some("*" <> s) -> {
                let p = int.parse(s)
                case p {
                  Ok(i) -> Ok(Mult(i))
                  _ -> Error(Nil)
                }
              }
              option.Some("/" <> s) -> {
                let p = int.parse(s)
                case p {
                  Ok(i) -> Ok(Div(i))
                  _ -> Error(Nil)
                }
              }
              option.Some(x) if has_arrow -> {
                let sides = string.split(x, "->")
                let first = list.first(sides)
                let last = list.last(sides)

                case first, last {
                  Ok(f), Ok(l) -> {
                    let from = int.parse(f)
                    let to = int.parse(l)
                    case from, to {
                      Ok(ff), Ok(tt) -> Ok(Replace(ff, tt))
                      _, _ -> Error(Nil)
                    }
                  }
                  _, _ -> Error(Nil)
                }
              }
              option.Some(ap) -> {
                let p = int.parse(ap)
                case p {
                  Ok(i) -> Ok(Append(i))
                  _ -> Error(Nil)
                }
              }
              _ -> Error(Nil)
            }
          })
          |> result.all()
        }
      }
    }
  }
}

pub fn execute_cmd_string(cmds: String) -> Result(Int, Nil) {
  let commands = parse_input(cmds)
  case commands {
    Error(_) -> Error(Nil)
    Ok(cmds) -> {
      Ok(execute_cmds(cmds))
    }
  }
}

fn execute_cmd(input: Int, cmd: Command) -> Int {
  let attempted = case cmd {
    Append(i) -> {
      case input {
        0 -> i
        x -> x * 10 + i
      }
    }
    Mult(i) -> input * i
    Div(i) -> input / i
    Bksp -> input / 10
    Oct -> result.unwrap(int.parse(int.to_base8(input)), -9999)
    Replace(a, b) -> {
      let from = int.to_string(a)
      let to = int.to_string(b)
      int.to_string(input)
      |> string.replace(from, to)
      |> int.parse
      |> result.unwrap(-8888)
    }
  }
  case attempted {
    x if x > 9999 -> input
    y -> y
  }
}

fn execute_cmds(input: List(Command)) -> Int {
  list.fold(input, 0, fn(acc, cmd) {
    case cmd {
      Append(i) -> {
        case acc {
          0 -> i
          x -> x * 10 + i
        }
      }
      Mult(i) -> acc * i
      Div(i) -> acc / i
      Bksp -> acc / 10
      Oct -> result.unwrap(int.parse(int.to_base8(acc)), -9999)
      Replace(a, b) -> {
        let from = int.to_string(a)
        let to = int.to_string(b)
        int.to_string(acc)
        |> string.replace(from, to)
        |> int.parse
        |> result.unwrap(-8888)
      }
    }
  })
}

fn make_combinations_3(l_in: List(x)) -> List(List(x)) {
  list.fold(l_in, [], fn(acc, l1) {
    list.fold(l_in, acc, fn(acc2, l2) {
      list.fold(l_in, acc2, fn(acc3, l3) { list.append(acc3, [[l1, l2, l3]]) })
    })
  })
}

fn make_combinations_2(l_in: List(x)) -> List(List(x)) {
  list.fold(l_in, [], fn(acc, l1) {
    list.fold(l_in, acc, fn(acc2, l2) { list.append(acc2, [[l1, l2]]) })
  })
}

pub fn find_reachable_numbers(input: String) -> Result(Int, Nil) {
  let commands = parse_input(input)

  case commands {
    Error(_) -> Error(Nil)
    Ok(cmds) -> {
      let combinations =
        list.combinations(cmds, 1)
        |> list.append(make_combinations_2(cmds))
        |> list.append(make_combinations_3(cmds))

      list.map(combinations, execute_cmds)
      |> list.unique
      |> list.sort(int.compare)
      |> list.fold(0, fn(acc, out) { acc + out })
      |> Ok
    }
  }
  // now we need all 3 or less permutations of these commands. 
}

// part 2
// need to keep going for another round of combinations until all the numbers stay the same?
// edit the machine to ignore 5 digit numbers

// need to move "try me" to "tried"
// when try me is empty, we're done
// write a recursive fucntion, can't do this with list.each I don't think. 

pub fn find_reachable_numbers2(input: String) -> Result(Int, Nil) {
  let commands = parse_input(input)

  case commands {
    Error(_) -> Error(Nil)
    Ok(cmds) -> {
      let reachable_numbers =
        find_reachable_numbers_recurse(cmds, set.new(), [0])
      echo reachable_numbers
      Ok(set.fold(reachable_numbers, 0, fn(acc, out) { acc + out }))
    }
  }
}

fn find_reachable_numbers_recurse(
  cmds: List(Command),
  seen: set.Set(Int),
  to_check: List(Int),
) -> set.Set(Int) {
  case to_check {
    [] -> seen
    _ -> {
      let new_seen =
        to_check
        |> list.map(fn(check_me) {
          list.map(cmds, fn(cmd) { execute_cmd(check_me, cmd) })
        })
        |> list.flatten
        |> set.from_list

      let all_seen = set.union(seen, new_seen)
      let not_checked = set.difference(new_seen, seen)

      find_reachable_numbers_recurse(cmds, all_seen, set.to_list(not_checked))
    }
  }
}
