import gleam/dict
import gleam/int
import gleam/io
import gleam/list
import gleam/option
import gleam/order
import gleam/result
import gleam/set
import gleam/string
import simplifile

// got to put them in order. "is at" then 
// "from B"
// Between X and Y

// A is at 10606,13707
// B is +17,-161 from A
// C is -91,+60 from D
// E is at 10379,13888
// G is +0,-0 from H
// SHOVEL is between F and C
// F is at 9960,13817
// D is between E and B

// A is at 10606,13707
// B is +17,-161 from A
// C is -91,+60 from D
// E is at 10379,13888
// G is +0,-0 from H
// S is between F and C
// F is at 9960,13817
// D is between E and B

type Coord =
  #(Int, Int)

type Instruction {
  At(coord: Coord)
  From(diff: Coord, target: String)
  Between(a: String, b: String)
}

type InstructionDef =
  #(String, Instruction)

fn parse_instruction(in: String) -> Result(InstructionDef, String) {
  case string.split(in, " is ") {
    [label, rest] -> {
      echo rest
      case rest {
        "at " <> coordss -> {
          echo coordss
          let m_coords =
            string.split(coordss, ",")
            |> list.try_map(int.parse)

          echo m_coords
          case m_coords {
            Ok([i, j]) -> Ok(#(label, At(#(i, j))))
            _ -> Error("Bad At")
          }
        }
        "between " <> labels -> {
          echo labels
          let m_labels = string.split(labels, " and ")

          echo m_labels
          case m_labels {
            [i, j] -> Ok(#(label, Between(i, j)))
            _ -> Error("Bad At")
          }
        }
        // C is -91,+60 from D
        froms -> {
          echo froms
          let assert Ok(#(coordss, target)) = string.split_once(froms, " from ")

          echo coordss
          let m_coords =
            string.split(coordss, ",")
            |> list.try_map(int.parse)

          case m_coords {
            Ok([i, j]) -> Ok(#(label, From(#(i, j), target)))
            _ -> Error("Bad At")
          }
        }
      }
    }
    _ -> Error("bad line")
  }
}

fn parse_instructions(in: String) -> Result(List(InstructionDef), String) {
  in
  |> string.split("\n")
  |> list.try_map(parse_instruction)
}

fn sort_by_dependency(inst: List(InstructionDef)) -> List(InstructionDef) {
  sort_by_dependency_inner(SortState([], set.new(), dict.new(), inst))
}

fn deps_for_inst(inst: InstructionDef) -> List(String) {
  case inst.1 {
    At(_) -> [inst.0]
    From(_, target) -> [inst.0, target]
    Between(a, b) -> [inst.0, a, b]
  }
}

type SortState {
  SortState(
    safe_list: List(InstructionDef),
    safe_set: set.Set(String),
    unsafe: dict.Dict(String, set.Set(InstructionDef)),
    remaining: List(InstructionDef),
  )
}

// when a safe thing has been found, add it to the safe list, the set, and pop all onto the queue
fn add_safe(
  state: SortState,
  resolved_dep: String,
  inst: InstructionDef,
) -> SortState {
  echo "add safe"
  echo inst
  let new_safe_list = [inst, ..state.safe_list]
  let new_safe_set = set.insert(state.safe_set, resolved_dep)
  let downstream =
    set.to_list(result.unwrap(dict.get(state.unsafe, resolved_dep), set.new()))
  // |> list.filter(fn(i) { i != inst })
  // filter out self when adding to the final result
  let new_remaining = list.append(downstream, state.remaining)
  let new_unsafe = dict.delete(state.unsafe, resolved_dep)

  // TODO should I drop the unsafe? I don't think we'll add new to it...
  SortState(new_safe_list, new_safe_set, new_unsafe, new_remaining)
}

fn add_unsafe(
  state: SortState,
  deps: List(String),
  inst: InstructionDef,
) -> SortState {
  echo "add_unsafe"
  echo inst
  let new_unsafe =
    list.fold(deps, state.unsafe, fn(acc, d) {
      dict.upsert(acc, d, fn(dep_list) {
        case dep_list {
          option.Some(dlist) -> set.insert(dlist, inst)
          option.None -> set.from_list([inst])
        }
      })
    })

  SortState(state.safe_list, state.safe_set, new_unsafe, state.remaining)
}

fn sort_by_dependency_inner(state: SortState) -> List(InstructionDef) {
  echo "Sort Inner"
  echo state.remaining
  case state.remaining {
    [] -> {
      echo "FINISHED SORT"
      echo state.unsafe
      assert list.all(dict.keys(state.unsafe), fn(k) {
        !set.contains(state.safe_set, k)
      })

      echo "whats elft"
      dict.to_list(state.unsafe)
      |> list.map(fn(bad_item) {
        let #(_, bad) = bad_item
        set.to_list(bad)
      })
      |> list.flatten()
      |> list.map(fn(badi) { list.length(deps_for_inst(badi)) })
      |> echo
      |> list.count(fn(i) { i < 2 })
      |> echo

      list.reverse(state.safe_list)
    }
    [next, ..rest] -> {
      let unmetdeps =
        deps_for_inst(next)
        |> echo
        |> list.filter(fn(d) { !set.contains(state.safe_set, d) })
        |> echo
      case unmetdeps {
        [] -> {
          assert list.all(deps_for_inst(next), set.contains(state.safe_set, _))
          sort_by_dependency_inner(SortState(..state, remaining: rest))
        }
        [resolved_dep] ->
          sort_by_dependency_inner(add_safe(
            SortState(..state, remaining: rest),
            resolved_dep,
            next,
          ))
        bad_deps -> {
          echo bad_deps
          sort_by_dependency_inner(add_unsafe(
            SortState(..state, remaining: rest),
            bad_deps,
            next,
          ))
        }
      }
    }
  }
}

fn map_from_inst(
  instructions: List(InstructionDef),
) -> Result(dict.Dict(String, Coord), String) {
  list.try_fold(instructions, dict.new(), fn(acc, inst) {
    case inst.1 {
      At(coord) -> Ok(dict.insert(acc, inst.0, coord))
      From(#(x, y), target) -> {
        let m_label_inst = dict.get(acc, inst.0)
        let m_target_isnt = dict.get(acc, target)

        case m_label_inst, m_target_isnt {
          Error(Nil), Error(Nil) -> Error("Missing Inst")
          Error(Nil), Ok(#(ti, tj)) ->
            Ok(dict.insert(acc, inst.0, #(x + ti, y + tj)))
          Ok(#(li, lj)), Error(Nil) ->
            Ok(dict.insert(acc, target, #(li - x, lj - y)))
          Ok(_), Ok(_) -> Error("too many inst")
        }
        // case dict.get(acc, target) {
        //   Error(Nil) -> Error("missing instruction")
        //   Ok(#(i, j)) -> Ok(dict.insert(acc, inst.0, #(x + i, y + j)))
        // }
      }

      // L = (a + b) / 2
      // a = 2L - b
      // b = 2L - a
      Between(a, b) -> {
        let m_label_inst = dict.get(acc, inst.0)
        let m_a_inst = dict.get(acc, a)
        let m_b_inst = dict.get(acc, b)
        case m_label_inst, m_a_inst, m_b_inst {
          Error(Nil), Ok(#(ai, aj)), Ok(#(bi, bj)) ->
            Ok(dict.insert(acc, inst.0, #({ ai + bi } / 2, { aj + bj } / 2)))
          Ok(#(li, lj)), Error(Nil), Ok(#(bi, bj)) ->
            Ok(dict.insert(acc, a, #(2 * li - bi, 2 * lj - bj)))
          Ok(#(li, lj)), Ok(#(ai, aj)), Error(Nil) ->
            Ok(dict.insert(acc, b, #(2 * li - ai, 2 * lj - aj)))
          _, _, _ -> Error("missing instructions")
        }
      }
    }
  })
}

pub fn day07_1() {
  case simplifile.read(from: "./src/day07.txt") {
    Ok(content) -> {
      echo "READ THAT FILE" <> content
      let input = string.trim(content)
      echo input
      find_shovel(input)
    }
    Error(_reason) -> Error("bad file rad")
  }
}

pub fn find_shovel(instructions_str: String) -> Result(Coord, String) {
  echo " start"

  case parse_instructions(instructions_str) {
    Error(s) -> Error(s)
    Ok(instructions) -> {
      echo "parsed clean"
      let answers =
        instructions
        |> sort_by_dependency
        |> echo
        |> map_from_inst
        |> echo

      case answers {
        Error(s) -> Error(s)
        Ok(clean_results) -> {
          echo "Time TO Print"
          list.each(dict.to_list(clean_results), fn(a) {
            io.println(a.0 <> string.inspect(a.1))
          })
          echo "PRINTED"
          dict.get(clean_results, "X")
          |> result.replace_error("no shovel")
        }
      }
    }
  }
}
