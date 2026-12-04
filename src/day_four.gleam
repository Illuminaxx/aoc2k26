import advent.{Day}
import gleam/dict
import gleam/int
import gleam/list
import gleam/option.{None}
import gleam/string

// Advent of Code 2026 - Day 4: Barcode Repair
// A barcode printer repeats its instructions until the barcode is long enough.
// `?` marks an unreadable color, which may be printed as anything.
// Part 1: total of the fewest instructions needed for each barcode.
// Part 2: the newlines were noise; it is one giant barcode.

pub const day =
  Day(
    day: 4,
    parse: parse_barcodes,
    part_a: total_instructions,
    expected_a: None,
    wrong_answers_a: [],
    part_b: part_two,
    expected_b: None,
    wrong_answers_b: [],
  )

/// The lines were really one long barcode, so join them and repair it once.
pub fn part_two(barcodes: List(List(String))) -> Int {
  barcodes |> list.flatten |> min_instructions
}

pub fn parse_barcodes(input: String) -> List(List(String)) {
  input
  |> string.trim
  |> string.split("\n")
  |> list.map(fn(line) { line |> string.trim |> string.to_graphemes })
}

pub fn total_instructions(barcodes: List(List(String))) -> Int {
  barcodes |> list.map(min_instructions) |> int.sum
}

/// The shortest repeating pattern that matches every known color. Positions
/// that are a multiple of the period apart must agree, ignoring `?`.
pub fn min_instructions(barcode: List(String)) -> Int {
  let length = int.max(list.length(barcode), 1)
  find_period(barcode, 1, length)
}

fn find_period(barcode: List(String), period: Int, length: Int) -> Int {
  case period >= length || fits(barcode, period) {
    True -> period
    False -> find_period(barcode, period + 1, length)
  }
}

fn fits(barcode: List(String), period: Int) -> Bool {
  barcode
  |> list.index_fold(Ok(dict.new()), fn(seen, color, index) {
    case seen, color {
      Error(Nil), _ -> seen
      _, "?" -> seen
      Ok(seen), _ ->
        case dict.get(seen, index % period) {
          Ok(known) if known != color -> Error(Nil)
          _ -> Ok(dict.insert(seen, index % period, color))
        }
    }
  })
  |> result_is_ok
}

fn result_is_ok(result: Result(a, b)) -> Bool {
  case result {
    Ok(_) -> True
    Error(_) -> False
  }
}
