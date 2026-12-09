import advent.{Day}
import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option.{None}
import gleam/order
import gleam/result
import gleam/string

// Advent of Code 2026 - Day 1: Dusty Shed
// Part 1: multiply the three most common IDs.
// Part 2: multiply the three least common IDs.

pub const day =
  Day(
    day: 1,
    parse: id_counts,
    part_a: part_one,
    expected_a: None,
    wrong_answers_a: [],
    part_b: part_two,
    expected_b: None,
    wrong_answers_b: [],
  )

pub fn part_one(counts: List(#(Int, Int))) -> Int {
  product_of_first_three(counts, most_common_first)
}

pub fn part_two(counts: List(#(Int, Int))) -> Int {
  product_of_first_three(counts, least_common_first)
}

/// Returns `#(id, occurrences)` pairs for every ID in the input.
pub fn id_counts(input: String) -> List(#(Int, Int)) {
  input
  |> parse_ids
  |> count_ids
  |> dict.to_list
}

fn parse_ids(input: String) -> List(Int) {
  input
  |> string.split("\n")
  |> list.filter_map(fn(line) { int.parse(string.trim(line)) })
}

fn count_ids(ids: List(Int)) -> Dict(Int, Int) {
  list.fold(ids, dict.new(), add_one)
}

fn add_one(counts: Dict(Int, Int), id: Int) -> Dict(Int, Int) {
  let seen_before = dict.get(counts, id) |> result.unwrap(0)
  dict.insert(counts, id, seen_before + 1)
}

fn most_common_first(a: #(Int, Int), b: #(Int, Int)) -> order.Order {
  int.compare(b.1, a.1)
}

fn least_common_first(a: #(Int, Int), b: #(Int, Int)) -> order.Order {
  int.compare(a.1, b.1)
}

fn product_of_first_three(
  counts: List(#(Int, Int)),
  by: fn(#(Int, Int), #(Int, Int)) -> order.Order,
) -> Int {
  let first_three = counts |> list.sort(by) |> list.take(3)
  list.fold(first_three, 1, multiply_by_id)
}

fn multiply_by_id(product: Int, entry: #(Int, Int)) -> Int {
  product * entry.0
}
