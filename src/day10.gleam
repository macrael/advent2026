import gleam/dict
import gleam/float
import gleam/int
import gleam/io
import gleam/list
import gleam/option
import gleam/result
import gleam/string
import util
import yog/builder/grid
import yog/internal/priority_queue
import yog/model
import yog/pathfinding/dijkstra

fn lists_from_string(input: String) -> List(List(String)) {
  input
  |> string.split("\n")
  |> list.map(string.split(_, ""))
}

// #######
// #@#...#
// #.#.#.#
// #...#.#
// #.#####
// #....S#
// #######

// #, ., @, S

pub fn min_inst_for_map(input: String) -> Int {
  // parse into a grid, set all the edges, search
  let crystal_map =
    input
    |> lists_from_string
    |> grid.from_2d_list(model.Undirected, fn(from_char, to_char) {
      case from_char, to_char {
        "#", _ | _, "#" -> False
        _, _ -> True
      }
    })

  // echo model.all_edges(crystal_map.graph)

  // get all the @s
  let starts =
    model.nodes(crystal_map.graph)
    |> dict.to_list
    |> list.filter(fn(n) { n.1 == "@" })
    |> echo

  let ends =
    model.nodes(crystal_map.graph)
    |> dict.to_list
    |> list.filter(fn(n) { n.1 == "S" })
    |> echo

  let valid_paths =
    list.map(starts, fn(s) {
      list.map(ends, fn(e) {
        dijkstra.shortest_path(
          in: crystal_map.graph,
          from: s.0,
          to: e.0,
          with_zero: 0,
          with_add: int.add,
          with_compare: int.compare,
        )
      })
    })
    |> echo
    |> list.flatten
    |> list.filter_map(fn(path) {
      case path {
        option.Some(p) -> Ok(p)
        option.None -> Error(Nil)
      }
    })
    |> echo

  list.map(valid_paths, fn(p) { list.length(p.nodes) - 1 })
  |> echo
  |> list.fold(0, int.add)
}

pub fn map_inst_products(input: String) -> Int {
  let maps = string.split(input, "\n\n")

  list.map(maps, min_inst_for_map)
  |> list.fold(1, int.multiply)
}

// made it to 2772622

pub fn map_inst_products_trip(input: String) -> Int {
  let maps = string.split(input, "\n\n")

  list.map(maps, parallel_play)
  |> echo
  |> list.fold(1, int.multiply)
}

type Direction {
  Up
  Down
  Left
  Right
}

fn get_bots(g: grid.Grid(String, Int)) {
  model.nodes(g.graph)
  |> dict.to_list
  |> list.filter(fn(n) { n.1 == "@" })
}

fn coord_from_dir(coord: #(Int, Int), dir: Direction) -> #(Int, Int) {
  case dir {
    Up -> #(coord.0 - 1, coord.1)
    Down -> #(coord.0 + 1, coord.1)
    Left -> #(coord.0, coord.1 - 1)
    Right -> #(coord.0, coord.1 + 1)
  }
}

// type Coord =
//   #(Int, Int)

// fn split_rows(
//   remaining: List(Coord),
//   so_far: List(List(Coord)),
// ) -> List(List(Coord)) {
//   case remaining {
//     [] -> list.reverse(so_far)
//     [first, ..] -> {
//       let #(row, rest_rows) =
//         list.split_while(remaining, fn(c) { c.0 == first.0 })
//       split_rows(rest_rows, [row, ..so_far])
//     }
//   }
// }

// fn grid_string(g: grid.Grid(String, Int)) -> String {
//   model.all_nodes(g.graph)
//   |> list.map(grid.id_to_coord(_, g.cols))
//   |> list.sort(fn(a, b) {
//     case a.0 == b.0 {
//       True -> int.compare(a.1, b.1)
//       False -> int.compare(a.0, b.0)
//     }
//   })
//   |> split_rows([])
//   |> list.map(fn(row) {
//     list.map(row, fn(coord) {
//       let id = grid.coord_to_id(coord.0, coord.1, g.cols)
//       model.node(g.graph, id)
//       |> result.unwrap("X")
//     })
//     |> string.join("")
//   })
//   |> string.join("\n")
// }

fn perform_dir(
  g: grid.Grid(String, Int),
  dir: Direction,
) -> grid.Grid(String, Int) {
  let bots = get_bots(g)
  list.fold(bots, g, fn(acc, bot) {
    let bot_idx = bot.0
    let bot_coords = grid.id_to_coord(bot_idx, g.cols)

    let next_coords = coord_from_dir(bot_coords, dir)
    let next_idx = grid.coord_to_id(next_coords.0, next_coords.1, g.cols)

    case model.has_edge(acc.graph, bot_idx, next_idx) {
      False -> acc
      True -> {
        let new_graph =
          model.add_node(acc.graph, bot_idx, ".")
          |> model.add_node(next_idx, "@")

        grid.Grid(..g, graph: new_graph)
      }
    }
  })
}

fn bots_score(
  g: grid.Grid(String, Int),
  scored_nodes: List(dict.Dict(Int, Int)),
) -> Int {
  // io.println("SCORING")
  // io.println(grid_string(g))
  // io.println(string.inspect(get_bots(g)))
  g
  |> get_bots
  |> list.fold(0, fn(acc, bot) {
    // io.println("BOT  " <> string.inspect(bot))
    let bot_scores =
      list.filter_map(scored_nodes, fn(scores) { dict.get(scores, bot.0) })
    case bot_scores {
      [x] -> acc + x
      _ -> {
        io.println(string.inspect(bot_scores))
        panic
      }
    }
  })
}

fn scored_maps(g: grid.Grid(String, Int)) -> List(dict.Dict(Int, Int)) {
  model.nodes(g.graph)
  |> dict.to_list
  |> list.filter(fn(n) { n.1 == "S" })
  |> list.map(fn(end) {
    dijkstra.single_source_distances_int(in: g.graph, from: end.0)
  })
}

// UDLRRRLLD
// path so far, bot score at that location,
// can push pop a route

type RoPath =
  List(Direction)

fn add_neighbors(p: PathMap) -> List(PathMap) {
  // io.println("Add N")
  list.map([Up, Down, Left, Right], fn(dir) {
    let new_p = list.append(p.path, [dir])
    let new_g = perform_dir(p.grid, dir)
    let new_s =
      int.to_float(bots_score(new_g, p.c_scored_nodes))
      +. {
        int.to_float(list.length(p.c_scored_nodes))
        *. int.to_float(list.length(new_p))
      }
    PathMap(
      path: new_p,
      grid: new_g,
      distance_from_start: p.distance_from_start + 1,
      score: new_s,
      c_scored_nodes: p.c_scored_nodes,
    )
  })
}

// path, map there, score
type PathMap {
  PathMap(
    path: RoPath,
    grid: grid.Grid(String, Int),
    distance_from_start: Int,
    score: Float,
    c_scored_nodes: List(dict.Dict(Int, Int)),
  )
}

// pq = list of all things in speed order? when you visit one you pop it and push neighbors into queue

// fn print_pm(p: PathMap, seen: dict.Dict(d, g), pq: priority_queue.Queue(x)) {
//   let path_string =
//     p.path
//     |> list.map(fn(d) {
//       case d {
//         Up -> "U"
//         Down -> "D"
//         Left -> "L"
//         Right -> "R"
//       }
//     })
//     |> string.join("")

//   path_string
//   <> " "
//   <> int.to_string(p.distance_from_start)
//   <> " "
//   <> int.to_string(dict.size(seen))
//   <> " "
//   <> int.to_string(priority_queue.count(pq))
//   // io.println(p)
// }

// fn dijksra_romp_worked(
//   pq: priority_queue.Queue(PathMap),
//   seen: set.Set(grid.Grid(String, Int)),
// ) -> RoPath {
//   let closest_res = priority_queue.pop(pq)
//   case closest_res {
//     Error(Nil) -> panic
//     Ok(#(closest, rest)) -> {
//       io.println_error(grid_string(closest.grid))

//       // io.println("CEHKING")
//       io.println_error(print_pm(closest, seen, pq))
//       let hiscore = bots_score(closest.grid, closest.c_scored_nodes)
//       case hiscore {
//         0 -> {
//           // io.println("DONE WITH IT")

//           priority_queue.to_list(pq)
//           |> list.map(fn(p) {
//             let path_string =
//               p.path
//               |> list.map(fn(d) {
//                 case d {
//                   Up -> "U"
//                   Down -> "D"
//                   Left -> "L"
//                   Right -> "R"
//                 }
//               })
//               |> string.join("")

//             path_string <> " " <> float.to_string(p.score)
//           })
//           |> string.join("\n")
//           // |> io.println

//           closest.path
//         }
//         _ -> {
//           let unseen_neighbors =
//             add_neighbors(closest)
//             |> list.filter(fn(neigh) {
//               let cont = set.contains(seen, neigh.grid)
//               // echo "CONT " <> string.inspect(cont)
//               !cont
//             })

//           let new_q =
//             list.fold(unseen_neighbors, rest, fn(q, neigh) {
//               priority_queue.push(q, neigh)
//             })

//           let new_seen =
//             list.fold(unseen_neighbors, seen, fn(s, neigh) {
//               set.insert(s, neigh.grid)
//             })

//           dijksra_romp(new_q, new_seen)
//         }
//       }
//     }
//   }
// }

// TODO: I need to stop considering board states I've reached before, the whole thing is a node/boardstate

// fn dijksra_romp(
//   pq: priority_queue.Queue(PathMap),
//   seen: dict.Dict(grid.Grid(String, Int), Int),
// ) -> RoPath {
//   let closest_res = priority_queue.pop(pq)
//   case closest_res {
//     Error(Nil) -> panic
//     Ok(#(closest, rest)) -> {
//       // io.println_error(grid_string(closest.grid))

//       // io.println("CEHKING")
//       // io.println_error(print_pm(closest, seen, pq))

//       case dict.size(seen) {
//         x if x % 1000 == 0 -> {
//           io.println_error("Seeen " <> int.to_string(x))
//         }
//         x if x > 100_000 -> panic
//         _ -> Nil
//       }

//       let hiscore = bots_score(closest.grid, closest.c_scored_nodes)
//       case hiscore {
//         0 -> {
//           // io.println("DONE WITH IT")

//           priority_queue.to_list(pq)
//           |> list.map(fn(p) {
//             let path_string =
//               p.path
//               |> list.map(fn(d) {
//                 case d {
//                   Up -> "U"
//                   Down -> "D"
//                   Left -> "L"
//                   Right -> "R"
//                 }
//               })
//               |> string.join("")

//             path_string <> " " <> float.to_string(p.score)
//           })
//           |> string.join("\n")
//           // |> io.println

//           closest.path
//         }
//         _ -> {
//           let unseen_neighbors =
//             add_neighbors(closest)
//             |> list.filter(fn(neigh) {
//               let m_seen_dist = dict.get(seen, neigh.grid)
//               case m_seen_dist {
//                 Error(Nil) -> True
//                 Ok(seen_dist) -> neigh.distance_from_start < seen_dist
//               }
//             })

//           let new_q = list.fold(unseen_neighbors, rest, priority_queue.push)

//           let new_seen =
//             list.fold(unseen_neighbors, seen, fn(s, neigh) {
//               dict.insert(s, neigh.grid, neigh.distance_from_start)
//             })

//           dijksra_romp(new_q, new_seen)
//         }
//       }
//     }
//   }
// }

fn dijksra_romp_fast(
  pq: priority_queue.Queue(PathMap),
  seen: dict.Dict(grid.Grid(String, Int), Int),
) -> RoPath {
  let closest_res = priority_queue.pop(pq)
  case closest_res {
    Error(Nil) -> panic
    Ok(#(closest, rest)) -> {
      // io.println_error(grid_string(closest.grid))

      // io.println("CEHKING")
      // io.println_error(print_pm(closest, seen, pq))

      case dict.size(seen) {
        x if x % 1000 == 0 -> {
          io.println_error("Seeen " <> int.to_string(x))
        }
        x if x > 100_000 -> panic
        _ -> Nil
      }

      let hiscore = bots_score(closest.grid, closest.c_scored_nodes)
      case hiscore {
        0 -> {
          // io.println("DONE WITH IT")

          priority_queue.to_list(pq)
          |> list.map(fn(p) {
            let path_string =
              p.path
              |> list.map(fn(d) {
                case d {
                  Up -> "U"
                  Down -> "D"
                  Left -> "L"
                  Right -> "R"
                }
              })
              |> string.join("")

            path_string <> " " <> float.to_string(p.score)
          })
          |> string.join("\n")
          // |> io.println

          closest.path
        }
        _ -> {
          let unseen_neighbors =
            add_neighbors(closest)
            |> list.filter(fn(neigh) {
              let m_seen_dist = dict.get(seen, neigh.grid)
              case m_seen_dist {
                Error(Nil) -> True
                Ok(seen_dist) -> neigh.distance_from_start < seen_dist
              }
            })

          let new_q = list.fold(unseen_neighbors, rest, priority_queue.push)

          let new_seen =
            list.fold(unseen_neighbors, seen, fn(s, neigh) {
              dict.insert(s, neigh.grid, neigh.distance_from_start)
            })

          dijksra_romp_fast(new_q, new_seen)
        }
      }
    }
  }
}

pub fn parallel_play(input: String) -> Int {
  let crystal_map =
    input
    |> lists_from_string
    |> grid.from_2d_list(model.Undirected, fn(from_char, to_char) {
      case from_char, to_char {
        "#", _ | _, "#" -> False
        _, _ -> True
      }
    })

  // use djikstrasa to get distance from complete for every square
  let scores = scored_maps(crystal_map)

  // fn "square after move" or w/e to see where we are. 

  // try a* on a made up graph and see 

  io.println("STARTING")
  let start =
    PathMap(
      [],
      crystal_map,
      0,
      int.to_float(bots_score(crystal_map, scores)),
      scores,
    )
  let q =
    priority_queue.new(fn(a: PathMap, b) { float.compare(a.score, b.score) })

  // let low = PathMap([Up], crystal_map, 1.0, scores)
  // let mid = PathMap([Left], crystal_map, 2.0, scores)
  // let high = PathMap([Left], crystal_map, 3.0, scores)
  // let top = PathMap([Left], crystal_map, 4.0, scores)

  // let popped =
  //   priority_queue.push(q, mid)
  //   |> priority_queue.push(top)
  //   |> priority_queue.push(high)
  //   |> priority_queue.push(low)
  //   |> priority_queue.pop()

  // echo "POPPPIN OFF"
  // popped
  // |> result.map(fn(r) { r.0.path })
  // |> echo

  echo " STARTIN GLOOP"
  let res =
    dijksra_romp_fast(priority_queue.push(q, start), dict.new())
    |> echo

  echo "ENDED LOOP"
  let path_string =
    res
    |> list.map(fn(d) {
      case d {
        Up -> "U"
        Down -> "D"
        Left -> "L"
        Right -> "R"
      }
    })
    |> string.join("")

  io.println_error(path_string)

  list.length(res)
}

pub fn day10_1() {
  util.read_string_file("./src/day10.txt")
  |> result.map(map_inst_products)
}

pub fn day10_2() {
  util.read_string_file("./src/day10.txt")
  |> result.map(map_inst_products_trip)
}
// 0: RRRDDRDDDUULLDDDDLLDDRRUURRDDDDRR
// 1: > 2_772_622 seen and stopped 
//  225_000 DDDDRDDRRRRUUUURRDDDDLLDDRRRRRR

//2:  DDDDDDDDDDRDDRRRRDDDDRRRRUULLUUUUUURRUURRRDDDRRRRRDDDRDRUURRDDDDDDDDDD

// 3: 
