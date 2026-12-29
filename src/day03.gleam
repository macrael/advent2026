import gleam/dict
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

pub fn day01_2() -> Result(Int, Nil) {
  case simplifile.read(from: "./src/day03.txt") {
    Ok(content) -> {
      echo "READ THAT FILE" <> content
      let input = string.trim(content)
      echo input
      safe_count_mapped_trees(input)
    }
    Error(_reason) -> Error(Nil)
  }
}

// get you a dict with valid trees in it
fn tree_map(mapin: String) -> Result(dict.Dict(#(Int, Int), Nil), Nil) {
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
      Ok({
        list.index_map(list_of_list, fn(row, i) {
          list.index_map(row, fn(plot, j) {
            case plot {
              Tree -> #(i, j)
              _ -> #(-1000, -1000)
            }
          })
        })
        |> list.flatten()
        |> list.filter(fn(item) { item != #(-1000, -1000) })
        |> list.map(fn(item) { #(item, Nil) })
        |> dict.from_list()
      })
    }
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

pub fn safe_count_mapped_trees(mapin: String) -> Result(Int, Nil) {
  case tree_map(mapin) {
    Error(_) -> Error(Nil)
    Ok(map_array) -> {
      Ok(count_parsed_mapped_trees(map_array))
    }
  }
}

fn count_parsed_mapped_trees(map_dict: dict.Dict(#(Int, Int), Nil)) -> Int {
  echo "TIME TO DO IT RIGHT"

  dict.to_list(map_dict)
  |> list.fold(0, fn(acc, tree_coord) {
    // given one tree
    // check all trees that are left and down of it
    let foo =
      map_dict
      |> dict.to_list()
      |> list.filter(fn(tree) {
        let first_tree = tree_coord.0
        let second_tree = tree.0

        second_tree.0 > first_tree.0 && second_tree.1 >= first_tree.1
      })
      |> list.fold(0, fn(acc2, valid_tree) {
        // now we check to see if this is a rotated square. 
        let first_tree = tree_coord.0
        let second_tree = valid_tree.0

        let xd = second_tree.0 - first_tree.0
        let yd = second_tree.1 - first_tree.1

        let third_tree = #(first_tree.0 + yd, first_tree.1 - xd)
        let fourth_tree = #(second_tree.0 + yd, second_tree.1 - xd)

        let third_exists = dict.has_key(map_dict, third_tree)
        let fourth_exists = dict.has_key(map_dict, fourth_tree)

        case third_exists, fourth_exists {
          True, True -> acc2 + 1
          _, _ -> acc2
        }
      })
    acc + foo
  })
}
