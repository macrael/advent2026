import gleam/int
import gleam/string

// Day 8 time
pub fn day8_1() -> String {
  find_in_password("qwdbpkgr", 1614, 16)
}

// Day 8 time
pub fn day8_2() -> String {
  find_in_password1("qwdbpkgr", 100_000_000_001_614, 16)
}

fn expand_password(so_far: String, step: Int) -> String {
  so_far <> string.reverse(string.slice(so_far, step - 1, step))
}

fn expand_password_to_len(
  so_far: String,
  step: Int,
  target_len: Int,
) -> String {
  case string.length(so_far) {
    x if x >= target_len -> so_far
    _ -> {
      expand_password(so_far, step)
      |> expand_password_to_len(step + 1, target_len)
    }
  }
}

// OK probably need to think this through. 
// every go, we take a long and a reverse

// we dont' care about the middle bits that we'll never read.........

// how many steps are we talking

// SUM N = (N * (N + 1)) / 2

// 100_000_000_000_060 = (N * (N +1 )) / 2
// 200_000_000_000_060 = (N * (N +1 )) 
// 200_000_000_000_060 = (N^2 + N + 0)

// 14_142_136 STEPS required.  -- maybe doable? 
// we need double that. so we can read from 14M to 14+14M
// LOTS of unneeded stuff. 
// need to calculate exactly the length we'll have then before that last thing. 

pub fn find_n(try: Int) -> Int {
  let sum = { try * { try + 1 } } / 2
  case sum {
    x if x > 100_000_000_000_060 -> try
    _ -> find_n(try + 1)
  }
}

// fn find_long_in_password(
//   so_far: String,
//   step: Int,
//   cut_off_len: Int,
//   find_start: Int,
//   find_len: Int,
// ) {
//   let take = string.slice(so_far, 0, step)
//   let remainder = string.slice(so_far, 1, string.length(so_far))

//   let new_str = remainder <> string.reverse(take)
// }

pub fn find_in_password(seed: String, start: Int, len: Int) -> String {
  expand_password_to_len(seed, 1, start + len)
  |> string.slice(start - 1, len)
}

fn steps_to_start(step: Int, length: Int, start: Int) -> #(Int, Int) {
  let new_len = length + step
  case new_len {
    x if x > start -> {
      echo "PREV: "
        <> int.to_string(step - 1)
        <> "  l: "
        <> int.to_string(length)
      #(step, length)
    }
    _ -> steps_to_start(step + 1, new_len, start)
  }
}

// step 14_142_135 -> len 99999998250185
// step 14_142_136 -> len 100000012392321

// can we just modify to go until it's long enough? what am I up to now? 
// isn't that what it did before? 
// no we're modifing it until it's long enough to match the READ we'll need to do
// which gets written way before we'd get to reading it. 

// lets calculate exactly whats going to be copied into place there. 

// step 14_142_136 will copy starting at 14_142_136 -> x*2

// so generate until we're at that length. 

pub fn find_in_password1(seed: String, start: Int, len: Int) -> String {
  let #(last_step, penultimate_len) =
    steps_to_start(1, string.length(seed), start)
    |> echo

  let source_length =
    last_step * 2
    |> echo

  let source_string = expand_password_to_len(seed, 1, source_length)
  // |> echo

  let search_adjusted =
    start - penultimate_len - 1
    |> echo

  let target_string =
    string.reverse(string.slice(source_string, last_step - 1, last_step))
  // |> echo

  string.slice(target_string, search_adjusted, len)
  |> echo
}
