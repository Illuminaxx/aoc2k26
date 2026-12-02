import advent.{Day}
import gleam/dict.{type Dict}
import gleam/list
import gleam/option.{None, Some}
import gleam/result
import gleam/string

// Advent of Code 2026 - Day 2: Fulminating Farmland
// Waypoints repeat as "roygbv". The robot starts on red and, for each
// instruction, travels to the very next waypoint of that color.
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

/// Distance of the best rearrangement of `program`: at each step the robot
/// takes the longest move still available. Each color gives a different
/// distance from a given position, so there are never ties.
pub fn max_distance(program: String) -> Int {
  program
  |> string.trim
  |> string.to_graphemes
  |> list.fold(dict.new(), fn(counts, color) {
    let index = color_index(color)
    dict.insert(counts, index, remaining(counts, index) + 1)
  })
  |> greedy(0, 0)
}

fn greedy(counts: Dict(Int, Int), position: Int, total: Int) -> Int {
  case best_move(counts, position, 6) {
    Error(Nil) -> total
    Ok(d) -> {
      let target = { position + d } % 6
      let counts = dict.insert(counts, target, remaining(counts, target) - 1)
      greedy(counts, target, total + d)
    }
  }
}

/// Longest distance (6 down to 1) that lands on a color still in stock.
fn best_move(
  counts: Dict(Int, Int),
  position: Int,
  d: Int,
) -> Result(Int, Nil) {
  case d {
    0 -> Error(Nil)
    _ ->
      case remaining(counts, { position + d } % 6) > 0 {
        True -> Ok(d)
        False -> best_move(counts, position, d - 1)
      }
  }
}

fn remaining(counts: Dict(Int, Int), index: Int) -> Int {
  dict.get(counts, index) |> result.unwrap(0)
}

/// Total distance travelled by the robot when following `program`.
pub fn total_distance(program: String) -> Int {
  program
  |> string.trim
  |> string.to_graphemes
  |> list.fold(#(0, 0), fn(state, color) {
    let #(position, total) = state
    let target = color_index(color)
    #(target, total + distance(position, target))
  })
  |> fn(state) { state.1 }
}

/// Distance from one position in the cycle to the next waypoint at `to`.
/// Staying on the same color means a full lap of 6.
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
