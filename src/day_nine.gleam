import advent.{Day}
import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option.{None}
import gleam/result
import gleam/string

// Advent of Code 2026 - Day 9: Peaceful Parlor
// Part 1: print time of the traces we can deduce.
// Part 2: same, but all the traces must form one single loop.

pub const day =
  Day(
    day: 9,
    parse: parse_board,
    part_a: part_one,
    expected_a: None,
    wrong_answers_a: [],
    part_b: part_two,
    expected_b: None,
    wrong_answers_b: [],
  )

pub type Shape {
  Vertical
  Horizontal
  CornerF
  Corner7
  CornerL
  CornerJ
}

pub type Direction {
  Up
  Down
  Left
  Right
}

// #(row, column)
pub type Position =
  #(Int, Int)

// Each tile keeps the shapes it can still be.
// Obstructions are not in the dict: a `#` and the outside of the board
// behave the same way, nothing can connect to them.
pub type Board =
  Dict(Position, List(Shape))

const all_shapes = [Vertical, Horizontal, CornerF, Corner7, CornerL, CornerJ]

const all_directions = [Up, Down, Left, Right]

// ---- Parsing ----

pub fn parse_board(input: String) -> Board {
  input
  |> string.trim
  |> string.split("\n")
  |> list.index_map(parse_row)
  |> list.flatten
  |> dict.from_list
}

fn parse_row(line: String, row: Int) -> List(#(Position, List(Shape))) {
  line
  |> string.trim
  |> string.to_graphemes
  |> list.index_map(fn(char, column) { parse_tile(char, row, column) })
  |> result.values
}

// Error for an obstruction. result.values keeps only the Ok.
fn parse_tile(
  char: String,
  row: Int,
  column: Int,
) -> Result(#(Position, List(Shape)), Nil) {
  case possible_shapes(char) {
    Ok(shapes) -> Ok(#(#(row, column), shapes))
    Error(Nil) -> Error(Nil)
  }
}

fn possible_shapes(char: String) -> Result(List(Shape), Nil) {
  case char {
    "#" -> Error(Nil)
    "." -> Ok(all_shapes)
    "|" -> Ok([Vertical])
    "-" -> Ok([Horizontal])
    "F" -> Ok([CornerF])
    "7" -> Ok([Corner7])
    "L" -> Ok([CornerL])
    "J" -> Ok([CornerJ])
    _ -> panic as "unknown tile"
  }
}

// ---- Shapes and directions ----

fn connects(shape: Shape, direction: Direction) -> Bool {
  case shape, direction {
    Vertical, Up | Vertical, Down -> True
    Horizontal, Left | Horizontal, Right -> True
    CornerF, Down | CornerF, Right -> True
    Corner7, Down | Corner7, Left -> True
    CornerL, Up | CornerL, Right -> True
    CornerJ, Up | CornerJ, Left -> True
    _, _ -> False
  }
}

fn opposite(direction: Direction) -> Direction {
  case direction {
    Up -> Down
    Down -> Up
    Left -> Right
    Right -> Left
  }
}

fn neighbour(position: Position, direction: Direction) -> Position {
  let #(row, column) = position
  case direction {
    Up -> #(row - 1, column)
    Down -> #(row + 1, column)
    Left -> #(row, column - 1)
    Right -> #(row, column + 1)
  }
}

// ---- Part 1: deduce the shapes ----

// Can the tile have this shape, looking at one direction only?
fn fits_direction(
  board: Board,
  position: Position,
  shape: Shape,
  direction: Direction,
) -> Bool {
  let facing = opposite(direction)
  case dict.get(board, neighbour(position, direction)) {
    Error(Nil) -> !connects(shape, direction)
    Ok(neighbour_shapes) ->
      case connects(shape, direction) {
        True -> list.any(neighbour_shapes, fn(s) { connects(s, facing) })
        False -> list.any(neighbour_shapes, fn(s) { !connects(s, facing) })
      }
  }
}

fn fits(board: Board, position: Position, shape: Shape) -> Bool {
  list.all(all_directions, fn(direction) {
    fits_direction(board, position, shape, direction)
  })
}

// One pass over the board. Each tile is checked against the old board,
// so the order we go through the dict doesn't matter.
fn refine(board: Board) -> Board {
  dict.map_values(board, fn(position, shapes) {
    list.filter(shapes, fn(shape) { fits(board, position, shape) })
  })
}

// Start again until a pass doesn't remove anything.
fn deduce(board: Board) -> Board {
  let refined = refine(board)
  case refined == board {
    True -> board
    False -> deduce(refined)
  }
}

// ---- Print time ----

fn base_time(shape: Shape) -> Int {
  case shape {
    Vertical -> 2
    Horizontal -> 3
    CornerF -> 5
    Corner7 -> 7
    CornerL -> 11
    CornerJ -> 13
  }
}

fn position_factor(position: Position) -> Int {
  let #(row, column) = position
  1 + row + 1000 * column
}

// A tile counts only when there is exactly one shape left.
fn print_time(tile: #(Position, List(Shape))) -> Int {
  let #(position, shapes) = tile
  case shapes {
    [shape] -> base_time(shape) * position_factor(position)
    _ -> 0
  }
}

fn sum_print_times(board: Board) -> Int {
  board
  |> dict.to_list
  |> list.map(print_time)
  |> int.sum
}

pub fn total_print_time(board: Board) -> Int {
  board
  |> deduce
  |> sum_print_times
}

pub fn part_one(board: Board) -> String {
  board
  |> total_print_time
  |> int.to_string
}

// ---- Part 2: only one loop ----

// The directions that all the remaining shapes have in common.
// Careful: list.all on an empty list is True, so we handle [] first.
fn sure_directions(board: Board, position: Position) -> List(Direction) {
  case dict.get(board, position) {
    Ok([]) -> []
    Ok(shapes) ->
      list.filter(all_directions, fn(direction) {
        list.all(shapes, fn(shape) { connects(shape, direction) })
      })
    Error(Nil) -> []
  }
}

// An end is a tile that is sure about only one of its two connections.
fn find_ends(board: Board) -> List(Position) {
  list.filter(dict.keys(board), fn(position) {
    list.length(sure_directions(board, position)) == 1
  })
}

// A tile in the middle of the chain has two sure directions.
// One of them goes back to the tile we come from, we take the other one.
fn tile_after(
  current: Position,
  previous: Position,
  first: Direction,
  second: Direction,
) -> Position {
  case neighbour(current, first) == previous {
    True -> neighbour(current, second)
    False -> neighbour(current, first)
  }
}

// Follows the chain until the other end, and counts the tiles on the way.
// The chain never stops on a tile with no sure direction: when a tile is sure
// about a connection, its neighbour is sure about it too (deduce did that).
fn follow_chain(
  board: Board,
  previous: Position,
  current: Position,
  size: Int,
) -> #(Position, Int) {
  case sure_directions(board, current) {
    [first, second] -> {
      let next = tile_after(current, previous, first, second)
      follow_chain(board, current, next, size + 1)
    }
    _ -> #(current, size)
  }
}

// From one end of a chain, gives the other end and the size of the chain.
fn find_other_end(board: Board, start: Position) -> #(Position, Int) {
  case sure_directions(board, start) {
    [direction] -> follow_chain(board, start, neighbour(start, direction), 2)
    _ -> #(start, 1)
  }
}

fn direction_to(from: Position, to: Position) -> Result(Direction, Nil) {
  list.find(all_directions, fn(direction) { neighbour(from, direction) == to })
}

// If both ends of a chain are next to each other and the chain doesn't
// contain every tile, linking them would close a loop too early.
// A chain of 2 tiles is skipped: its ends are next to each other because
// they are linked together.
fn find_early_loop(
  board: Board,
  start: Position,
  total: Int,
) -> Result(#(Position, Direction), Nil) {
  let #(end, size) = find_other_end(board, start)
  let is_partial_chain = size > 2 && size < total
  case is_partial_chain {
    False -> Error(Nil)
    True ->
      case direction_to(start, end) {
        Ok(direction) -> Ok(#(start, direction))
        Error(Nil) -> Error(Nil)
      }
  }
}

fn find_early_loops(board: Board) -> List(#(Position, Direction)) {
  let total = dict.size(board)
  board
  |> find_ends
  |> list.filter_map(fn(start) { find_early_loop(board, start, total) })
}

// The tile can't have a shape that connects towards this direction anymore.
fn forbid_direction(
  board: Board,
  position: Position,
  direction: Direction,
) -> Board {
  case dict.get(board, position) {
    Ok(shapes) -> {
      let allowed = list.filter(shapes, fn(s) { !connects(s, direction) })
      dict.insert(board, position, allowed)
    }
    Error(Nil) -> board
  }
}

fn forbid_all(board: Board, forbidden: List(#(Position, Direction))) -> Board {
  case forbidden {
    [] -> board
    [#(position, direction), ..rest] ->
      board
      |> forbid_direction(position, direction)
      |> forbid_all(rest)
  }
}

// Deduce, forbid the early loops, and start again until nothing changes.
fn repair(board: Board) -> Board {
  let deduced = deduce(board)
  let restricted = forbid_all(deduced, find_early_loops(deduced))
  case restricted == deduced {
    True -> deduced
    False -> repair(restricted)
  }
}

pub fn total_repaired_print_time(board: Board) -> Int {
  board
  |> repair
  |> sum_print_times
}

pub fn part_two(board: Board) -> String {
  board
  |> total_repaired_print_time
  |> int.to_string
}
