import gleam/dict
import gleam/list
import gleam/option
import gleam/result
import gleam/set
import gleam/string
import simplifile

fn add_to_nodes(
  nodes: dict.Dict(String, List(String)),
  a: String,
  b: String,
) -> dict.Dict(String, List(String)) {
  dict.upsert(nodes, a, fn(edges) {
    case edges {
      option.Some(es) -> [b, ..es]
      option.None -> [b]
    }
  })
  |> dict.upsert(b, fn(edges) {
    case edges {
      option.Some(es) -> [a, ..es]
      option.None -> [a]
    }
  })
}

fn parse_nodes(
  input: String,
) -> Result(dict.Dict(String, List(String)), String) {
  input
  |> string.split("\n")
  |> list.fold(Ok(dict.new()), fn(maybe_nodes, line) {
    case maybe_nodes {
      Error(_) -> Error("bad split")
      Ok(nodes) -> {
        let first_split = string.split_once(line, "-")
        case first_split {
          Ok(#(node_name, tail)) -> {
            let edges = string.split(tail, ",")

            list.fold(edges, nodes, fn(line_nodes, edge) {
              // given an edge and our node_name, we need to add to the dict
              add_to_nodes(line_nodes, node_name, edge)
            })
            |> Ok
          }
          _ -> Error("soemthing wrong")
        }
      }
    }
  })
}

fn diag_from_corner(
  nodes: dict.Dict(String, List(String)),
  so_far: List(String),
) -> Result(List(String), String) {
  echo so_far
  case list.reverse(so_far) {
    [corner] -> {
      case dict.get(nodes, corner) {
        Ok([e1, e2, ..]) -> {
          let mes1 = dict.get(nodes, e1)
          let mes2 = dict.get(nodes, e2)

          case mes1, mes2 {
            Ok(es1), Ok(es2) -> {
              // need to get the edge in common of these two
              let common =
                set.intersection(set.from_list(es1), set.from_list(es2))
                |> set.to_list
              case common {
                [y, x] if y == corner ->
                  diag_from_corner(nodes, list.append(so_far, [x]))
                [x, y] if y == corner ->
                  diag_from_corner(nodes, list.append(so_far, [x]))
                _ -> Error("bad corner?")
              }
            }
            _, _ -> Error("no edges")
          }
        }
        _ -> Error("no corner")
      }
    }
    [curr, prev, ..] -> {
      case dict.get(nodes, curr) {
        Ok([_a, _b]) -> Ok(so_far)
        Ok([a, b, c, d]) -> {
          // ok we've got 4 edges, what's the dealio. 
          list.try_map([a, b, c, d], fn(edge) { dict.get(nodes, edge) })
          |> result.replace_error("foobar1")
          |> echo
          |> result.map(fn(good_list) {
            echo good_list
            list.filter(good_list, fn(edges) { !list.contains(edges, prev) })
          })
          |> echo
          |> result.try(fn(leading_edges) {
            case leading_edges {
              [es1, es2] -> {
                let common =
                  set.intersection(set.from_list(es1), set.from_list(es2))
                  |> set.to_list
                case common {
                  [y, x] if y == curr ->
                    diag_from_corner(nodes, list.append(so_far, [x]))
                  [x, y] if y == curr ->
                    diag_from_corner(nodes, list.append(so_far, [x]))
                  _ -> Error("bad corners?")
                }
              }
              _ -> Error("wrong leading edges")
            }
          })
        }
        _ -> Error("wrong curr edges")
      }
    }
    _ -> Error("dropped too little")
  }
}

fn midpoint(l: List(x)) -> Result(x, String) {
  case l {
    [] -> Error("bad dates1")
    foo -> {
      let len = list.length(foo)
      let drop_len = len / 2
      echo drop_len
      let leftover = list.drop(foo, drop_len)
      echo foo
      echo leftover
      list.first(leftover)
      |> result.replace_error("bad first")
    }
  }
}

pub fn day06_1() -> Result(String, String) {
  case simplifile.read(from: "./src/day06.txt") {
    Ok(content) -> {
      echo "READ THAT FILE" <> content
      let input = string.trim(content)
      echo input
      find_middle_node(input)
    }
    Error(_reason) -> Error("bad file rad")
  }
}

pub fn day06_2() -> Result(String, String) {
  case simplifile.read(from: "./src/day06.txt") {
    Ok(content) -> {
      echo "READ THAT FILE" <> content
      let input = string.trim(content)
      echo input
      find_rotated_node(input)
    }
    Error(_reason) -> Error("bad file rad")
  }
}

fn first_row_from_corner(
  nodes: dict.Dict(String, List(String)),
  so_far: List(String),
) -> Result(List(String), String) {
  echo "FIRST ROW"
  echo so_far
  let backwards = list.reverse(so_far)
  case backwards {
    [x] -> {
      echo "in first corner"
      let maybe_next =
        dict.get(nodes, x)
        |> result.try(list.first)
        |> result.replace_error("no first edge")

      case maybe_next {
        Error(a) -> Error(a)
        Ok(n) -> {
          first_row_from_corner(nodes, list.reverse([n, ..backwards]))
        }
      }
    }
    [last, ..prev] -> {
      // pick the edge we haven't seen before that has 3 or 2 friends
      let maybe_next =
        dict.get(nodes, last)
        |> result.replace_error("not here")
        |> result.try(
          list.try_map(_, fn(e) {
            let nes = dict.get(nodes, e)
            case nes {
              Error(_) -> Error("no edge")
              Ok(es) -> Ok(#(e, es))
            }
          }),
        )
        |> echo
        |> result.map(
          list.filter(_, fn(ne) {
            let len = list.length(ne.1)
            let forward = !list.contains(prev, ne.0)
            len <= 3 && forward
          }),
        )

      case maybe_next {
        Error(a) -> Error(a)
        Ok([n]) -> {
          case list.length(n.1) {
            2 -> Ok(list.reverse([n.0, ..backwards]))
            _ -> first_row_from_corner(nodes, list.reverse([n.0, ..backwards]))
          }
        }
        _ -> Error("bad bad")
      }
    }
    [] -> Error("400 bad call")
  }
}

fn next_row_from_row(
  nodes: dict.Dict(String, List(String)),
  placed: set.Set(String),
  so_far: List(List(String)),
) -> Result(List(List(String)), String) {
  echo "EDGE ROW"

  let len_nodes = dict.size(nodes)
  let len_placed = set.size(placed)
  case len_nodes == len_placed {
    True -> Ok(so_far)
    False -> {
      let next_row =
        list.last(so_far)
        |> result.replace_error("no row")
        |> result.try(
          list.try_map(_, fn(top) {
            let maybe_next =
              dict.get(nodes, top)
              |> result.map(list.filter(_, fn(e) { !set.contains(placed, e) }))
            case maybe_next {
              Ok([next]) -> Ok(next)
              _ -> Error("bad dates2")
            }
          }),
        )

      case next_row {
        Error(s) -> Error(s)
        Ok(next) -> {
          let new_placed = set.union(placed, set.from_list(next))
          let new_so_far = list.append(so_far, [next])
          next_row_from_row(nodes, new_placed, new_so_far)
        }
      }
    }
  }
}

fn matrix_from_corner(
  nodes: dict.Dict(String, List(String)),
  corner: String,
) -> Result(List(List(String)), String) {
  first_row_from_corner(nodes, [corner])
  |> echo
  |> result.try(fn(first_row) {
    let seen = set.from_list(first_row)
    next_row_from_row(nodes, seen, [first_row])
  })
}

pub fn find_middle_node(node_str: String) -> Result(String, String) {
  let maybe_nodes = parse_nodes(node_str)
  case maybe_nodes {
    Error(_) -> Error("foobar2")
    Ok(nodes) -> {
      echo nodes

      let maybe_corner =
        nodes
        |> dict.to_list()
        |> list.find(fn(node) { list.length(node.1) == 2 })

      case maybe_corner {
        Error(_) -> Error("bad initial corner")
        Ok(corner) -> {
          diag_from_corner(nodes, [corner.0])
          |> result.try(midpoint)
        }
      }
    }
  }
}

fn coords_dict(matrix: List(List(String))) -> dict.Dict(String, #(Int, Int)) {
  list.index_fold(matrix, dict.new(), fn(acc, row, i) {
    list.index_fold(row, acc, fn(acc2, node, j) {
      dict.insert(acc2, node, #(i, j))
    })
  })
}

type Coord =
  #(Int, Int)

fn coord_diffs(a: Coord, b: Coord, c: Coord) {
  [#(b.0 - a.0, b.1 - a.1), #(c.0 - a.0, c.1 - a.1), #(c.0 - b.0, c.1 - b.1)]
}

pub fn find_rotated_node(node_str: String) -> Result(String, String) {
  let maybe_nodes = parse_nodes(node_str)
  case maybe_nodes {
    Error(s) -> Error(s)
    Ok(nodes) -> {
      echo nodes

      let maybe_corner =
        nodes
        |> dict.to_list()
        |> list.find(fn(node) { list.length(node.1) == 2 })

      case maybe_corner {
        Error(_) -> Error("bad initial corner")
        Ok(corner) -> {
          echo "matrix time"
          let m =
            matrix_from_corner(nodes, corner.0)
            |> result.map(coords_dict)

          case m {
            Error(x) -> Error(x)
            Ok(maa) -> {
              let coords =
                ["1", "2", "3", "2026"]
                |> list.try_map(dict.get(maa, _))

              case coords {
                Error(_) -> Error("foo")
                Ok([ac, bc, cc, fc]) -> {
                  echo "did we?"
                  echo coord_diffs(ac, bc, cc)

                  let assert [ar, br, cr, fr] =
                    list.map([ac, bc, cc, fc], fn(c) { #(-c.1, -c.0) })

                  echo "rotated"
                  echo coord_diffs(ar, br, cr)

                  echo "EXPECTED"
                  //ID 1 at 11,20, place the light with 
                  //ID 2 at 10,22, and place the light with 
                  //ID 3 at 12,20,
                  // let xa = #(11, 20)
                  // let xb = #(10, 22)
                  // let xc = #(12, 20)

                  // The light with ID 1 goes at coordinates 47,30.
                  // The light with ID 2 goes at coordinates 29,59.
                  // The light with ID 3 goes at coordinates 56,35.
                  let xa = #(47, 30)
                  let xb = #(29, 59)
                  let xc = #(56, 35)

                  echo coord_diffs(xa, xb, xc)

                  echo "final"
                  echo #(xa.0 - ar.0 + fr.0, xa.1 - ar.1 + fr.1)

                  Error("done")
                }
                _ -> Error("No")
              }
            }
          }
        }
      }
    }
  }
}
