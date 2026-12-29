import gleam/erlang/process
import gleam/int
import gleam/list
import gleam/option
import gleam/otp/actor
import gleam/regexp
import gleam/result
import gleam/set
import gleam/string
import util

const pi_item_number = 2026

// acc = acc + 48 if acc < 460
// acc = 1538 - acc
// acc = 2109 - acc if acc > 1055
// acc = acc + 513
// acc = acc + -8 if acc > 1554
// acc = 3937 - acc
// acc = 4773 - acc if acc > 2385
// acc = acc + 1 if acc > 2380
// acc = 4765 - acc if acc < 2382
// acc = acc + -1 if acc < 2384
// acc = 4769 - acc if acc < 2385
// acc = acc + -359

type Operation {
  Add(Int)
  Sub(Int)
}

type Condition {
  Lt(Int)
  Gt(Int)
}

type Instruction {
  Instruction(op: Operation, cond: option.Option(Condition))
}

fn add_regex() {
  let assert Ok(re) = regexp.from_string("^acc\\s=\\sacc\\s\\+\\s(-?\\d+)")
  re
}

fn sub_regex() {
  let assert Ok(re) = regexp.from_string("^acc\\s=\\s(-?\\d+)\\s-")
  re
}

fn lt_regex() {
  let assert Ok(re) = regexp.from_string("if\\sacc\\s<\\s(-?\\d+)$")
  re
}

fn gt_regex() {
  let assert Ok(re) = regexp.from_string("if\\sacc\\s>\\s(-?\\d+)$")
  re
}

fn find_one_int_or_nah(
  check: String,
  rx: regexp.Regexp,
) -> Result(Int, String) {
  // echo check
  let matches = regexp.scan(with: rx, content: check)
  // echo matches
  case matches {
    [match] ->
      case match.submatches {
        [option.Some(one)] ->
          one |> int.parse |> result.replace_error("bad parse")
        _ -> Error("no submatch")
      }
    _ -> Error("no match")
  }
}

fn parse_program(program: String) -> Result(List(Instruction), String) {
  string.split(program, "\n")
  |> list.try_map(fn(line) {
    // echo line
    let add_res = find_one_int_or_nah(line, add_regex())
    let sub_res = find_one_int_or_nah(line, sub_regex())

    let lt_res = find_one_int_or_nah(line, lt_regex())
    let gt_res = find_one_int_or_nah(line, gt_regex())

    let op = case add_res, sub_res {
      Ok(add), Error(_) -> Ok(Add(add))
      Error(_), Ok(sub) -> Ok(Sub(sub))
      _, _ -> Error("NO DICE")
    }

    let cond = case lt_res, gt_res {
      Ok(lt), Error(_) -> Ok(option.Some(Lt(lt)))
      Error(_), Ok(gt) -> Ok(option.Some(Gt(gt)))
      Error("no match"), Error("no match") -> Ok(option.None)
      _, _ -> Error("Bad TT")
    }

    // echo op
    // echo cond
    case op, cond {
      Ok(iop), Ok(icnd) -> Ok(Instruction(iop, icnd))
      _, _ -> Error("Bad Line")
    }
  })
}

fn execute_inst(input: Int, inst: Instruction) -> Int {
  // eval cond
  let cond = case inst.cond {
    option.None -> True
    option.Some(Gt(gt)) -> input > gt
    option.Some(Lt(lt)) -> input < lt
  }

  case cond {
    False -> input
    True -> {
      case inst.op {
        Add(add) -> input + add
        Sub(sub) -> sub - input
      }
    }
  }
}

pub fn run_program(program: String, start: Int) -> Result(Int, String) {
  parse_program(program)
  |> result.map(list.fold(_, start, execute_inst))
}

pub fn day11_1() {
  util.read_string_file("./src/day11.txt")
  |> result.replace_error("Bad Read")
  |> result.try(run_program(_, pi_item_number))
}

// acc = acc + 48 if acc < 460
// acc = 1538 - acc
// acc = 2109 - acc if acc > 1055
// acc = acc + -513
// acc = acc + -8 if acc > -1554
// acc = 3937 - acc
// acc = 4773 - acc if acc > 2385
// acc = acc + 1 if acc > 2380
// acc = 4765 - acc if acc < 2382
// acc = acc + -1 if acc < 2384
// acc = 4769 - acc if acc < 2385
// acc = acc + -359

// out = in + foo
// in = out - foo

// out = foo - in
// out + in = foo
// in = foo - out

// out = [90] + 10  = 100
// 90 = [100] - 10

// acc = acc + 48 if acc < 460

// out = in + 10 if in < 100

// 90 -> 100
// 100 -> 100
// 91 -> 101
// 92 -> 102

// rev, 100, 101, 102, 103, 104, 105, 106, 107, 108, 109 all double up

// [90, 100] 
// [85, 95]
// [110, 120]

// 130, only works one way. 

// out = 100 + 10 if 100 < 460 = [148]  --> 148 - 48 = 100
// out = 500 + 48 if 500 < 460 = [500] --> 500 - 48 = 452

// out = 2026
// out = acc + -359 // === [2385]
// out = 4769 - acc if acc < 2385  // ===  [2384 ,2385]
// out = acc + -1 if acc < 2384 // , [2384 , 2385]

fn reverse_inst_list(inst: Instruction, input: Int) -> List(Int) {
  let adjusted = case inst.op {
    Add(add) -> input - add
    Sub(sub) -> sub - input
  }

  // echo "adj: " <> int.to_string(adjusted) <> " in: " <> int.to_string(input)

  case inst.cond {
    option.None -> [adjusted]
    option.Some(cond) -> {
      let matches = case cond {
        Gt(gt) -> #(adjusted > gt, input <= gt)
        Lt(lt) -> #(adjusted < lt, input >= lt)
      }

      case matches.0, matches.1 {
        True, False -> [adjusted]
        True, True -> [adjusted, input]
        False, True -> [input]
        False, False -> []
      }
    }
  }
}

fn iterate_program_list(
  remaining: List(Instruction),
  valid_inputs: List(Int),
) -> List(Int) {
  case remaining {
    [] -> valid_inputs
    [next, ..rest] -> {
      echo string.inspect(list.length(valid_inputs))
        <> "::"
        <> string.inspect(next)
      valid_inputs
      |> list.map(reverse_inst_list(next, _))
      |> list.flatten()
      |> iterate_program_list(rest, _)
    }
  }
}

fn go_reverse_list(program: List(Instruction), start: Int) {
  iterate_program_list(program, [start])
  |> list.length
}

fn reverse_inst_set(
  valids: set.Set(Int),
  inst: Instruction,
  input: Int,
) -> set.Set(Int) {
  let adjusted = case inst.op {
    Add(add) -> input - add
    Sub(sub) -> sub - input
  }

  // echo "adj: " <> int.to_string(adjusted) <> " in: " <> int.to_string(input)

  case inst.cond {
    option.None -> set.insert(valids, adjusted)
    option.Some(cond) -> {
      let matches = case cond {
        Gt(gt) -> #(adjusted > gt, input <= gt)
        Lt(lt) -> #(adjusted < lt, input >= lt)
      }

      case matches.0, matches.1 {
        True, False -> set.insert(valids, adjusted)
        True, True -> set.insert(valids, adjusted) |> set.insert(input)
        False, True -> set.insert(valids, input)
        False, False -> valids
      }
    }
  }
}

fn iterate_program_set(
  remaining: List(Instruction),
  valid_inputs: set.Set(Int),
) -> set.Set(Int) {
  case remaining {
    [] -> valid_inputs
    [next, ..rest] -> {
      echo string.inspect(set.size(valid_inputs))
        <> "::"
        <> string.inspect(next)
      valid_inputs
      |> set.fold(set.new(), fn(acc, input) {
        reverse_inst_set(acc, next, input)
      })
      |> iterate_program_set(rest, _)
    }
  }
}

fn go_reverse_set(program: List(Instruction), start: Int) {
  iterate_program_set(program, set.from_list([start]))
  |> set.size
}

type Threes(k) {
  None
  One(k)
  Two(k, k)
}

fn reverse_inst_rec(inst: Instruction, input: Int) -> Threes(Int) {
  let adjusted = case inst.op {
    Add(add) -> input - add
    Sub(sub) -> sub - input
  }

  // echo "adj: " <> int.to_string(adjusted) <> " in: " <> int.to_string(input)

  case inst.cond {
    option.None -> One(adjusted)
    option.Some(cond) -> {
      let matches = case cond {
        Gt(gt) -> #(adjusted > gt, input <= gt)
        Lt(lt) -> #(adjusted < lt, input >= lt)
      }

      case matches.0, matches.1 {
        True, False -> One(adjusted)
        True, True -> Two(adjusted, input)
        False, True -> One(input)
        False, False -> None
      }
    }
  }
}

fn iterate_prog_inputs_rec(
  acc: List(Int),
  inst: Instruction,
  remaining_inputs: List(Int),
) -> List(Int) {
  case remaining_inputs {
    [] -> acc
    [next, ..rest] -> {
      let next_acc = case reverse_inst_rec(inst, next) {
        None -> acc
        One(i) -> [i, ..acc]
        Two(i, j) -> [i, j, ..acc]
      }

      iterate_prog_inputs_rec(next_acc, inst, rest)
    }
  }
}

fn iterate_program_rec(
  remaining: List(Instruction),
  valid_inputs: List(Int),
) -> List(Int) {
  case remaining {
    [] -> valid_inputs
    [next, ..rest] -> {
      echo string.inspect(list.length(valid_inputs))
        <> "::"
        <> string.inspect(next)
      iterate_program_rec(rest, iterate_prog_inputs_rec([], next, valid_inputs))
    }
  }
}

fn go_reverse_rec(program: List(Instruction), start: Int) {
  iterate_program_rec(program, [start])
  |> list.length
}

fn scan_to_actors(
  actors: List(actor.Started(process.Subject(LLMessage))),
  inst: List(Instruction),
  remaining_ins: List(Int),
) {
  let #(these, rest) =
    list.split(
      remaining_ins,
      list.length(remaining_ins) / list.length(actors) + 1,
    )
  case these {
    [] -> Nil
    next_all -> {
      let assert [a, ..resta] = actors
      let subj = a.data
      process.send(subj, ProcessChunk(inst, next_all))
      scan_to_actors(resta, inst, rest)
    }
  }
}

fn iterate_program_rec_ll(
  actors: List(actor.Started(process.Subject(LLMessage))),
  remaining: List(Instruction),
  valid_inputs: List(Int),
) -> List(Int) {
  let first4 = list.take(remaining, 8)
  echo first4
  let rest4 = list.drop(remaining, 8)

  case first4 {
    [] -> valid_inputs
    first -> {
      echo string.inspect(list.length(valid_inputs))
        <> "::"
        <> string.inspect(first)

      let splits =
        list.sized_chunk(
          valid_inputs,
          list.length(valid_inputs) / list.length(actors) + 1,
        )
      echo list.map(splits, list.length)

      echo "splitsville"
      list.zip(actors, splits)
      |> list.map(fn(tup) {
        let a = tup.0
        let s = tup.1
        // send things, then get results
        let subj = a.data
        process.send(subj, ProcessChunk(first4, s))

        a
      })
      |> list.map(fn(a) { process.call(a.data, 100_000_000, Get) })
      |> fn(ahh) {
        echo list.map(ahh, list.length)
        echo "flattening"
        let flat = list.flatten(ahh)
        echo "flat"
        flat
      }
      |> iterate_program_rec_ll(actors, rest4, _)
    }
  }
}

type LLMessage {
  ProcessChunk(insts: List(Instruction), inputs: List(Int))

  Get(reply_with: process.Subject(List(Int)))
}

fn make_ll_actor() {
  let assert Ok(actor) =
    actor.new([])
    |> actor.on_message(handle_ll_message)
    |> actor.start

  actor
}

fn handle_ll_message(
  state: List(Int),
  message: LLMessage,
) -> actor.Next(List(Int), LLMessage) {
  case message {
    ProcessChunk(insts, inputs) -> {
      echo "WORK ACTOR"
      let new_ins = iterate_program_rec(insts, inputs)
      actor.continue(new_ins)
    }

    Get(client) -> {
      echo "GET ACTOR"
      process.send(client, state)
      actor.continue([])
    }
  }
}

fn go_reverse_rec_ll(program: List(Instruction), start: Int) {
  let actors = [
    make_ll_actor(),
    make_ll_actor(),
    make_ll_actor(),
    make_ll_actor(),
    make_ll_actor(),
    make_ll_actor(),
    make_ll_actor(),
    make_ll_actor(),
  ]

  iterate_program_rec_ll(actors, program, [start])
  |> list.length
}

pub fn reverse_program(program: String, start: Int) -> Result(Int, String) {
  parse_program(program)
  |> result.map(list.reverse)
  |> result.map(go_reverse_rec(_, start))
}

pub fn day11_2() {
  util.read_string_file("./src/day11.txt")
  |> result.replace_error("Bad Read")
  |> result.try(reverse_program(_, pi_item_number))
}
