import gleam/result
import gleam/string
import simplifile
import gleam/list
import gleam/dict
import gleam/option
import gleam/int

fn read_int_list(filename: String) -> Result(List(Int), Nil) {

  let file_read = simplifile.read(filename)

  case file_read {
    Error(x) -> {
      echo "ERROR"
      echo x
      Error(Nil)
    }
    Ok(s) -> {
      string.trim(s)
      |> string.split("\n")
      |> list.map(int.parse)
      |> result.all
    }
  }
}

pub fn day01_final() {

  let ids = read_int_list("./src/day01_input.txt")

  let res = result.unwrap(ids, [])
  |> day01

  echo res
}


pub fn day01(ids: List(Int)) {
  echo "Hello, Joe!"

  // go through the list, 
  // collect counts into a map
  // read all the maps

  let counts = list.fold(ids, dict.new(), fn(acc, a) {
    dict.upsert(acc, a, fn(x) {
          case x {
          option.Some(i) -> i + 1
          option.None -> 0
        }
    })
  })

  echo counts

  // sort and take the top three
  let count_list = dict.to_list(counts)
    |> list.sort( fn(a, b) {
        int.compare(a.1, b.1)
      })

  echo count_list

  let assert [a, b, c, ..] = list.reverse(count_list)
   |> list.map( fn(a) {a.0} )

  let top_three = [a, b, c]

  echo top_three

  let sum = list.fold(top_three, 1, int.multiply)

  echo sum

}
