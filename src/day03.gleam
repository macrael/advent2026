import gleam/int
import gleam/list
import gleam/result
import gleam/string
import glearray
import simplifile

// #...#
// .....
// .....
// .....
// #...#

// .##..
// .##.#
// .....
// #.##.
// ..##.

pub type Plot {
  Empty
  Tree
}

pub fn day01_1() -> Result(Int, Nil) {
  case simplifile.read(from: "./src/day03.txt") {
    Ok(content) -> {
      echo "READ THAT FILE" <> content
      let input = string.trim(content)
      echo input
      safe_count_trees(input)
    }
    Error(_reason) -> Error(Nil)
  }
}

fn parse_trees(
  mapin: String,
) -> Result(glearray.Array(glearray.Array(Plot)), Nil) {
  let map_list =
    result.all(
      list.map(string.split(mapin, "\n"), fn(row) {
        let row_list =
          string.split(row, "")
          |> list.map(fn(plot_str) {
            case plot_str {
              "." -> Ok(Empty)
              "#" -> Ok(Tree)
              _ -> Error(Nil)
            }
          })
        result.all(row_list)
      }),
    )

  case map_list {
    Error(_) -> Error(Nil)
    Ok(list_of_list) -> {
      Ok(glearray.from_list(list.map(list_of_list, glearray.from_list)))
    }
  }
}

pub fn safe_count_trees(mapin: String) -> Result(Int, Nil) {
  case parse_trees(mapin) {
    Error(_) -> Error(Nil)
    Ok(map_array) -> {
      Ok(count_parsed_trees(map_array))
    }
  }
}

fn count_parsed_trees(map_array: glearray.Array(glearray.Array(Plot))) -> Int {
  echo "TIME TO DO IT RIGHT"
  list.index_fold(glearray.to_list(map_array), 0, fn(acc, row, rowi) {
    let row_list = glearray.to_list(row)
    acc
    + list.index_fold(row_list, 0, fn(acc_1, plot, coli) {
      echo "one time" <> int.to_string(rowi) <> " " <> int.to_string(coli)
      case plot {
        Empty -> acc_1
        Tree -> {
          echo "tree one"
          let #(_prev, row_rest) = list.split(row_list, coli + 1)
          echo row_rest
          acc_1
          + list.index_fold(row_rest, 0, fn(acc_2, next_plot, square_size) {
            // ok now we're looking for a square,
            // here we need to look for square along many different diagonals?
            // bounds are all the way to the right in the same row and all the way to the bottom in the same column. 
            // how many rotated squares corners are between those
            // each row below could have rotated corners on them. 
            // one less each row below? each on rotated once
            // next row is rotated twice. 
            // technically every other thing could be a rotated square? 
            // look at every tree to the left and below and see if there is a matching square. 
            case next_plot {
              Empty -> acc_2
              Tree -> {
                echo "tree two"
                // we have a potential square
                let ssize = square_size + 1
                let downi = rowi + ssize
                let overi = coli + ssize
                echo "check corner"
                  <> int.to_string(downi)
                  <> " "
                  <> int.to_string(overi)

                let down =
                  glearray.get(map_array, rowi + ssize)
                  |> result.try(fn(x) { glearray.get(x, coli) })
                let corner =
                  glearray.get(map_array, rowi + ssize)
                  |> result.try(fn(x) { glearray.get(x, coli + ssize) })
                case down, corner {
                  Ok(Tree), Ok(Tree) -> {
                    echo "FOund A Corner"
                    acc_2 + 1
                  }
                  _, _ -> acc_2
                }
              }
            }
          })
        }
      }
    })
  })
}
