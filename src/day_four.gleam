import advent.{Day}
import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option.{None}
import gleam/string

// Advent of Code 2026 - Day 4: Barcode Repair
// The barcode repeats the instructions; `?` can be any color.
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

/// Shortest repeating pattern that matches the known colors (ignoring `?`).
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

/// Does the barcode repeat every `period` colors?
fn fits(barcode: List(String), period: Int) -> Bool {
  matches_pattern(barcode, 0, period, dict.new())
}

/// `seen` remembers which color belongs to each place in the pattern.
fn matches_pattern(
  barcode: List(String),
  index: Int,
  period: Int,
  seen: Dict(Int, String),
) -> Bool {
  case barcode {
    [] -> True
    ["?", ..rest] -> matches_pattern(rest, index + 1, period, seen)
    [color, ..rest] -> {
      let place = index % period
      case dict.get(seen, place) {
        Ok(known) if known != color -> False
        _ ->
          matches_pattern(
            rest,
            index + 1,
            period,
            dict.insert(seen, place, color),
          )
      }
    }
  }
}
