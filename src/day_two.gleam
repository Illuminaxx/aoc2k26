import advent.{Day}
import gleam/dict.{type Dict}
import gleam/list
import gleam/option.{None, Some}
import gleam/result
import gleam/string

// Advent of Code 2026 - Day 2: Fulminating Farmland
// Waypoints repeat as "roygbv"; the robot goes to the next waypoint of each color.
// Part 1: total distance of the program as given.
// Part 2: rearrange the program so every move is as long as possible.

const colors = "roygbv"

pub const day =
  Day(
    day: 2,
    parse: string.trim,
    part_a: total_distance,
    expected_a: Some(3568),
    wrong_answers_a: [3562],
    part_b: max_distance,
    expected_b: None,
    wrong_answers_b: [],
  )

/// Distance of the best rearrangement: always take the longest move left.
/// Each color gives a different distance, so there are no ties.
pub fn max_distance(program: String) -> Int {
  let counts = count_colors(program)
  greedy(counts, 0, 0)
}

/// How many times each color (as an index) appears in the program.
fn count_colors(program: String) -> Dict(Int, Int) {
  program
  |> string.trim
  |> string.to_graphemes
  |> list.map(color_index)
  |> list.fold(dict.new(), add_color)
}

fn add_color(counts: Dict(Int, Int), index: Int) -> Dict(Int, Int) {
  dict.insert(counts, index, remaining(counts, index) + 1)
}

fn greedy(counts: Dict(Int, Int), position: Int, total: Int) -> Int {
  case best_move(counts, position, 6) {
    Error(Nil) -> total
    Ok(move) -> {
      let target = { position + move } % 6
      let counts = dict.insert(counts, target, remaining(counts, target) - 1)
      greedy(counts, target, total + move)
    }
  }
}

/// Longest distance (6 down to 1) that lands on a color still in stock.
fn best_move(
  counts: Dict(Int, Int),
  position: Int,
  move: Int,
) -> Result(Int, Nil) {
  case move {
    0 -> Error(Nil)
    _ ->
      case remaining(counts, { position + move } % 6) > 0 {
        True -> Ok(move)
        False -> best_move(counts, position, move - 1)
      }
  }
}

fn remaining(counts: Dict(Int, Int), index: Int) -> Int {
  dict.get(counts, index) |> result.unwrap(0)
}

/// Total distance travelled by the robot when following `program`.
pub fn total_distance(program: String) -> Int {
  let targets =
    program
    |> string.trim
    |> string.to_graphemes
    |> list.map(color_index)
  add_distances(targets, 0, 0)
}

fn add_distances(targets: List(Int), position: Int, total: Int) -> Int {
  case targets {
    [] -> total
    [target, ..rest] ->
      add_distances(rest, target, total + distance(position, target))
  }
}

/// Distance to the next waypoint at `to`; the same color is a full lap of 6.
fn distance(from: Int, to: Int) -> Int {
  case { to - from } % 6 {
    0 -> 6
    d if d < 0 -> d + 6
    d -> d
  }
}

fn color_index(color: String) -> Int {
  let assert Ok(#(before, _)) = string.split_once(colors, color)
  string.length(before)
}
