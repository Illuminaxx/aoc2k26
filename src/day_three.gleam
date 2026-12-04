import advent.{Day}
import gleam/list
import gleam/option.{None}
import gleam/set.{type Set}
import gleam/string

// Advent of Code 2026 - Day 3: Foggy Forest
// Part 1: count the squares whose four corners are all trees, where the
// squares are aligned with the grid.
// Part 2: same, but the squares may be rotated to any angle.

pub const day =
  Day(
    day: 3,
    parse: parse_trees,
    part_a: count_squares,
    expected_a: None,
    wrong_answers_a: [],
    part_b: count_rotated_squares,
    expected_b: None,
    wrong_answers_b: [],
  )

/// The set of `#(row, column)` positions that hold a tree.
pub fn parse_trees(input: String) -> Set(#(Int, Int)) {
  input
  |> string.trim
  |> string.split("\n")
  |> list.index_map(fn(line, row) {
    line
    |> string.to_graphemes
    |> list.index_map(fn(cell, col) { #(cell, col) })
    |> list.filter_map(fn(cell) {
      case cell {
        #("#", col) -> Ok(#(row, col))
        _ -> Error(Nil)
      }
    })
  })
  |> list.flatten
  |> set.from_list
}

/// Number of grid-aligned squares with a tree on each of their corners.
/// Every square is counted once, from its top-left corner and side length.
pub fn count_squares(trees: Set(#(Int, Int))) -> Int {
  let all = set.to_list(trees)
  list.fold(all, 0, fn(total, tree) {
    let #(row, col) = tree
    // A square needs a tree to the right and below; only try side lengths
    // that line up with a tree on the same row.
    let from_here =
      all
      |> list.count(fn(other) {
        let #(r, c) = other
        r == row
        && c > col
        && {
          let side = c - col
          set.contains(trees, #(row + side, col))
          && set.contains(trees, #(row + side, c))
        }
      })
    total + from_here
  })
}

/// Number of squares at any rotation with a tree on each corner.
/// Walk the edges of a square in one direction: exactly one of its four edge
/// vectors points into the quadrant `column > 0, row >= 0`. So every square is
/// counted once, from the tree that starts that edge.
pub fn count_rotated_squares(trees: Set(#(Int, Int))) -> Int {
  let all = set.to_list(trees)
  list.fold(all, 0, fn(total, tree) {
    let #(row, col) = tree
    list.count(all, fn(other) {
      let dr = other.0 - row
      let dc = other.1 - col
      // Edge vector (dr, dc) rotated a quarter turn is (-dc, dr).
      dc > 0
      && dr >= 0
      && set.contains(trees, #(row - dc, col + dr))
      && set.contains(trees, #(other.0 - dc, other.1 + dr))
    })
    + total
  })
}
