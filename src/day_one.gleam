import advent.{Day}
import gleam/dict
import gleam/int
import gleam/list
import gleam/option.{None, Some}
import gleam/order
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
  product_of_first_three(counts, fn(a, b) { int.compare(b.1, a.1) })
}

pub fn part_two(counts: List(#(Int, Int))) -> Int {
  product_of_first_three(counts, fn(a, b) { int.compare(a.1, b.1) })
}

/// Returns `#(id, occurrences)` pairs for every ID in the input.
pub fn id_counts(input: String) -> List(#(Int, Int)) {
  input
  |> string.split("\n")
  |> list.filter_map(fn(line) { int.parse(string.trim(line)) })
  |> list.fold(dict.new(), fn(counts, id) {
    dict.upsert(counts, id, fn(n) {
      case n {
        Some(n) -> n + 1
        None -> 1
      }
    })
  })
  |> dict.to_list
}

fn product_of_first_three(
  counts: List(#(Int, Int)),
  by: fn(#(Int, Int), #(Int, Int)) -> order.Order,
) -> Int {
  counts
  |> list.sort(by)
  |> list.take(3)
  |> list.fold(1, fn(product, entry) { product * entry.0 })
}
