import advent.{Day}
import gleam/dict.{type Dict}
import gleam/float
import gleam/int
import gleam/list
import gleam/option.{None, Some}
import gleam/result
import gleam/string
import point

// Advent of Code 2026 - Day 6: Obscured Airfield
// A tangled square grid of lights is described by its wire connections.
// Part 1: the ID of the light exactly in the middle of the grid.
// Part 2: orient the grid using three pinned lights, then locate light 2026.

pub const day =
  Day(
    day: 6,
    parse: parse_wires,
    part_a: middle_light,
    expected_a: None,
    wrong_answers_a: [],
    part_b: part_two,
    expected_b: None,
    wrong_answers_b: [],
  )

pub type Graph =
  Dict(Int, List(Int))

/// Connections aren't directional, so every wire is stored in both ends.
pub fn parse_wires(input: String) -> Graph {
  input
  |> string.trim
  |> string.split("\n")
  |> list.fold(dict.new(), fn(graph, line) {
    let assert Ok(#(light, others)) = string.split_once(string.trim(line), "-")
    let light = to_int(light)
    others
    |> string.split(",")
    |> list.map(to_int)
    |> list.fold(graph, fn(graph, other) {
      graph |> connect(light, other) |> connect(other, light)
    })
  })
}

fn connect(graph: Graph, from: Int, to: Int) -> Graph {
  dict.upsert(graph, from, fn(existing) {
    case existing {
      Some(lights) -> [to, ..lights]
      None -> [to]
    }
  })
}

fn to_int(text: String) -> Int {
  let assert Ok(n) = int.parse(string.trim(text))
  n
}

/// Number of wires between `start` and every light reachable from it.
fn distances(graph: Graph, start: Int) -> Dict(Int, Int) {
  spread(graph, [start], dict.from_list([#(start, 0)]), 0)
}

fn spread(
  graph: Graph,
  frontier: List(Int),
  seen: Dict(Int, Int),
  depth: Int,
) -> Dict(Int, Int) {
  case frontier {
    [] -> seen
    _ -> {
      let #(next, seen) =
        list.fold(frontier, #([], seen), fn(acc, light) {
          let neighbours = dict.get(graph, light) |> result.unwrap([])
          list.fold(neighbours, acc, fn(acc, neighbour) {
            let #(next, seen) = acc
            case dict.has_key(seen, neighbour) {
              True -> acc
              False -> #(
                [neighbour, ..next],
                dict.insert(seen, neighbour, depth + 1),
              )
            }
          })
        })
      spread(graph, next, seen, depth + 1)
    }
  }
}

/// The four corners are the only lights with just two wires.
fn corners(graph: Graph) -> List(Int) {
  graph
  |> dict.to_list
  |> list.filter(fn(entry) { list.length(entry.1) == 2 })
  |> list.map(fn(entry) { entry.0 })
}

/// The middle of the grid is the light whose farthest corner is closest.
pub fn middle_light(graph: Graph) -> Int {
  let corner_distances = corners(graph) |> list.map(distances(graph, _))

  let assert Ok(#(middle, _)) =
    graph
    |> dict.keys
    |> list.map(fn(light) {
      let farthest =
        corner_distances
        |> list.map(fn(from_corner) {
          let assert Ok(d) = dict.get(from_corner, light)
          d
        })
        |> list.fold(0, int.max)
      #(light, farthest)
    })
    |> list.reduce(fn(best, candidate) {
      case candidate.1 < best.1 {
        True -> candidate
        False -> best
      }
    })
  middle
}

type Point =
  #(Int, Int)

/// Lay the whole grid out on a plane. Corner A is the origin and corner B is
/// the corner next to it, so a light's distances from the two corners give
/// its coordinates (up to flipping and rotating the entire grid).
fn layout(graph: Graph) -> Dict(Int, Point) {
  let side = square_side(dict.size(graph))
  let assert [a, ..others] = corners(graph)
  let from_a = distances(graph, a)
  let assert Ok(b) =
    list.find(others, fn(corner) { dict.get(from_a, corner) == Ok(side - 1) })
  let from_b = distances(graph, b)
  dict.map_values(from_a, fn(light, da) {
    let assert Ok(db) = dict.get(from_b, light)
    let y = { da + db - { side - 1 } } / 2
    #(da - y, y)
  })
}

fn square_side(lights: Int) -> Int {
  let assert Ok(root) = int.square_root(lights)
  float.round(root)
}

/// The eight ways of flipping and rotating a grid.
fn orientations() -> List(fn(Point) -> Point) {
  [
    fn(p: Point) { #(p.0, p.1) },
    fn(p: Point) { #(-p.0, p.1) },
    fn(p: Point) { #(p.0, -p.1) },
    fn(p: Point) { #(-p.0, -p.1) },
    fn(p: Point) { #(p.1, p.0) },
    fn(p: Point) { #(-p.1, p.0) },
    fn(p: Point) { #(p.1, -p.0) },
    fn(p: Point) { #(-p.1, -p.0) },
  ]
}

/// Orient the grid so lights 1, 2 and 3 land on the given points, then
/// report where `light` ends up.
pub fn locate(graph: Graph, pinned: List(#(Int, Point)), light: Int) -> Point {
  let grid = layout(graph)
  let at = fn(id) {
    let assert Ok(point) = dict.get(grid, id)
    point
  }
  let assert [#(first, target), ..rest] = pinned
  let assert Ok(place) =
    list.find_map(orientations(), fn(orient) {
      let #(ox, oy) = orient(at(first))
      let shift = #(target.0 - ox, target.1 - oy)
      let place = fn(id) {
        let #(x, y) = orient(at(id))
        #(x + shift.0, y + shift.1)
      }
      case list.all(rest, fn(pin) { place(pin.0) == pin.1 }) {
        True -> Ok(place)
        False -> Error(Nil)
      }
    })
  place(light)
}

pub fn part_two(graph: Graph) -> String {
  locate(graph, [#(1, #(47, 30)), #(2, #(29, 59)), #(3, #(56, 35))], 2026)
  |> point.to_string
}
