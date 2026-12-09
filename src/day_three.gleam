import advent.{Day}
import gleam/int
import gleam/list
import gleam/option.{None}
import gleam/set.{type Set}
import gleam/string

// Advent of Code 2026 - Day 3: Foggy Forest
// Part 1: count the squares with a tree on each corner, aligned with the grid.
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

type Position =
  #(Int, Int)

/// The set of `#(row, column)` positions that hold a tree.
pub fn parse_trees(input: String) -> Set(Position) {
  input
  |> string.trim
  |> string.split("\n")
  |> list.index_map(trees_in_line)
  |> list.flatten
  |> set.from_list
}

fn trees_in_line(line: String, row: Int) -> List(Position) {
  line
  |> string.to_graphemes
  |> list.index_map(fn(cell, col) { #(cell, col) })
  |> list.filter_map(fn(cell) { tree_position(cell, row) })
}

fn tree_position(cell: #(String, Int), row: Int) -> Result(Position, Nil) {
  case cell {
    #("#", col) -> Ok(#(row, col))
    _ -> Error(Nil)
  }
}

/// Number of grid-aligned squares, counted from their top-left corner.
pub fn count_squares(trees: Set(Position)) -> Int {
  count_from_every_tree(trees, has_square)
}

/// Number of squares at any rotation. To count each square once, we only
/// follow the edge that points right and down.
pub fn count_rotated_squares(trees: Set(Position)) -> Int {
  count_from_every_tree(trees, has_rotated_square)
}

/// For every tree, count the other trees that make a square with it.
fn count_from_every_tree(
  trees: Set(Position),
  makes_square: fn(Set(Position), Position, Position) -> Bool,
) -> Int {
  let all = set.to_list(trees)
  all
  |> list.map(fn(tree) {
    list.count(all, fn(other) { makes_square(trees, tree, other) })
  })
  |> int.sum
}

/// `first` is the top-left corner and `second` the top-right corner.
fn has_square(trees: Set(Position), first: Position, second: Position) -> Bool {
  let #(row, col) = first
  let #(second_row, second_col) = second
  let side = second_col - col
  second_row == row
  && side > 0
  && set.contains(trees, #(row + side, col))
  && set.contains(trees, #(row + side, second_col))
}

/// `first` and `second` are the two ends of one edge of the square.
fn has_rotated_square(
  trees: Set(Position),
  first: Position,
  second: Position,
) -> Bool {
  let #(row, col) = first
  let #(second_row, second_col) = second
  let dr = second_row - row
  let dc = second_col - col
  // a quarter turn of (dr, dc) is (-dc, dr)
  dc > 0
  && dr >= 0
  && set.contains(trees, #(row - dc, col + dr))
  && set.contains(trees, #(second_row - dc, second_col + dr))
}
