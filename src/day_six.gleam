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
      let next = new_neighbours(graph, frontier, seen)
      let seen = mark_seen(seen, next, depth + 1)
      spread(graph, next, seen, depth + 1)
    }
  }
}

/// Lights next to the frontier that we haven't reached yet.
fn new_neighbours(
  graph: Graph,
  frontier: List(Int),
  seen: Dict(Int, Int),
) -> List(Int) {
  frontier
  |> list.flat_map(neighbours(graph, _))
  |> list.unique
  |> list.filter(fn(light) { !dict.has_key(seen, light) })
}

fn neighbours(graph: Graph, light: Int) -> List(Int) {
  dict.get(graph, light) |> result.unwrap([])
}

fn mark_seen(
  seen: Dict(Int, Int),
  lights: List(Int),
  depth: Int,
) -> Dict(Int, Int) {
  list.fold(lights, seen, fn(seen, light) { dict.insert(seen, light, depth) })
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

  let lights_with_farthest =
    graph
    |> dict.keys
    |> list.map(fn(light) { #(light, farthest_corner(corner_distances, light)) })

  let assert Ok(#(middle, _)) = list.reduce(lights_with_farthest, keep_closest)
  middle
}

/// Distance from `light` to the corner that is the farthest from it.
fn farthest_corner(corner_distances: List(Dict(Int, Int)), light: Int) -> Int {
  corner_distances
  |> list.map(fn(from_corner) { distance_to(from_corner, light) })
  |> list.fold(0, int.max)
}

fn distance_to(distances: Dict(Int, Int), light: Int) -> Int {
  let assert Ok(distance) = dict.get(distances, light)
  distance
}

/// Between two `#(light, farthest)` pairs, keep the one with the smaller distance.
fn keep_closest(best: #(Int, Int), candidate: #(Int, Int)) -> #(Int, Int) {
  case candidate.1 < best.1 {
    True -> candidate
    False -> best
  }
}

type Point =
  #(Int, Int)

/// Lay the grid out on a plane from the distances to two corners.
/// The result may be flipped or rotated.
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
type Orientation {
  Same
  MirrorX
  MirrorY
  MirrorBoth
  Swap
  SwapMirrorX
  SwapMirrorY
  SwapMirrorBoth
}

const all_orientations = [
  Same,
  MirrorX,
  MirrorY,
  MirrorBoth,
  Swap,
  SwapMirrorX,
  SwapMirrorY,
  SwapMirrorBoth,
]

fn orient(point: Point, orientation: Orientation) -> Point {
  let #(x, y) = point
  case orientation {
    Same -> #(x, y)
    MirrorX -> #(-x, y)
    MirrorY -> #(x, -y)
    MirrorBoth -> #(-x, -y)
    Swap -> #(y, x)
    SwapMirrorX -> #(-y, x)
    SwapMirrorY -> #(y, -x)
    SwapMirrorBoth -> #(-y, -x)
  }
}

/// Orient the grid on lights 1, 2 and 3, then report where `light` ends up.
pub fn locate(graph: Graph, pinned: List(#(Int, Point)), light: Int) -> Point {
  let grid = layout(graph)
  let assert Ok(#(orientation, shift)) =
    list.find_map(all_orientations, try_orientation(grid, pinned, _))
  place(grid, light, orientation, shift)
}

fn point_of(grid: Dict(Int, Point), light: Int) -> Point {
  let assert Ok(point) = dict.get(grid, light)
  point
}

/// Where `light` ends up once the grid is oriented, then moved by `shift`.
fn place(
  grid: Dict(Int, Point),
  light: Int,
  orientation: Orientation,
  shift: Point,
) -> Point {
  let #(x, y) = orient(point_of(grid, light), orientation)
  #(x + shift.0, y + shift.1)
}

/// If this orientation can put every pinned light on its point,
/// return it with the shift to apply afterwards.
fn try_orientation(
  grid: Dict(Int, Point),
  pinned: List(#(Int, Point)),
  orientation: Orientation,
) -> Result(#(Orientation, Point), Nil) {
  let assert [#(first, target), ..rest] = pinned
  let #(x, y) = orient(point_of(grid, first), orientation)
  let shift = #(target.0 - x, target.1 - y)
  let all_fit =
    list.all(rest, fn(pin) { place(grid, pin.0, orientation, shift) == pin.1 })
  case all_fit {
    True -> Ok(#(orientation, shift))
    False -> Error(Nil)
  }
}

pub fn part_two(graph: Graph) -> String {
  locate(graph, [#(1, #(47, 30)), #(2, #(29, 59)), #(3, #(56, 35))], 2026)
  |> point.to_string
}
