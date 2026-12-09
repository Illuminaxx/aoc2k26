import advent.{Day}
import gleam/int
import gleam/list
import gleam/option.{None}
import gleam/set.{type Set}
import gleam/string

// Advent of Code 2026 - Day 5: Rhythmic Factory
// A fancy microwave starts at 0 and has unusual buttons.
// Part 1: sum every distinct number reachable in at most three presses.
// Part 2: not revealed yet.

pub const day =
  Day(
    day: 5,
    parse: parse_buttons,
    part_a: sum_reachable,
    expected_a: None,
    wrong_answers_a: [],
    part_b: part_two,
    expected_b: None,
    wrong_answers_b: [],
  )

pub type Button {
  Append(String)
  Multiply(Int)
  Divide(Int)
  Replace(String, String)
  Octal
  Backspace
}

pub fn parse_buttons(input: String) -> List(Button) {
  input
  |> string.trim
  |> string.split("]")
  |> list.filter_map(fn(chunk) {
    case string.trim(chunk) {
      "[" <> body -> Ok(parse_button(body))
      _ -> Error(Nil)
    }
  })
}

fn parse_button(body: String) -> Button {
  case body {
    "oct" -> Octal
    "bksp" -> Backspace
    "*" <> n -> Multiply(to_int(n))
    "/" <> n -> Divide(to_int(n))
    _ ->
      case string.split_once(body, "->") {
        Ok(#(from, to)) -> Replace(from, to)
        Error(Nil) -> Append(body)
      }
  }
}

fn to_int(text: String) -> Int {
  let assert Ok(n) = int.parse(text)
  n
}

pub fn press(value: Int, button: Button) -> Int {
  case button {
    // Pressing a digit on a blank (0) screen simply replaces the 0.
    Append(a) -> to_int(int.to_string(value) <> a)
    Multiply(a) -> value * a
    Divide(a) -> value / a
    Replace(from, to) ->
      value
      |> int.to_string
      |> string.replace(from, to)
      |> to_int
    Octal -> {
      let assert Ok(digits) = int.to_base_string(value, 8)
      to_int(digits)
    }
    Backspace -> value / 10
  }
}

/// Every number reachable from 0 in at most `presses` button presses.
pub fn reachable(buttons: List(Button), presses: Int) -> Set(Int) {
  explore(buttons, presses, set.from_list([0]), set.from_list([0]))
}

fn explore(
  buttons: List(Button),
  presses: Int,
  seen: Set(Int),
  frontier: Set(Int),
) -> Set(Int) {
  case presses {
    0 -> seen
    _ -> {
      let next =
        frontier
        |> set.to_list
        |> list.flat_map(press_all(buttons, _))
        |> set.from_list
      explore(buttons, presses - 1, set.union(seen, next), next)
    }
  }
}

/// The result of pressing every button once on `value`.
fn press_all(buttons: List(Button), value: Int) -> List(Int) {
  list.map(buttons, press(value, _))
}

pub fn sum_reachable(buttons: List(Button)) -> Int {
  reachable(buttons, 3) |> set.to_list |> int.sum
}

/// A button that would push the display past four digits does nothing.
fn press_limited(value: Int, button: Button) -> Int {
  case press(value, button) {
    result if result > 9999 -> value
    result -> result
  }
}

/// Every number reachable from 0 with any number of presses on a
/// four-digit screen.
pub fn reachable_any(buttons: List(Button)) -> Set(Int) {
  explore_all(buttons, set.from_list([0]), [0])
}

fn explore_all(
  buttons: List(Button),
  seen: Set(Int),
  frontier: List(Int),
) -> Set(Int) {
  case frontier {
    [] -> seen
    [value, ..rest] -> {
      let new_values = new_values_from(buttons, value, seen)
      let seen = set.union(seen, set.from_list(new_values))
      explore_all(buttons, seen, list.append(new_values, rest))
    }
  }
}

/// Numbers reachable by one press on `value` that we haven't seen yet.
fn new_values_from(
  buttons: List(Button),
  value: Int,
  seen: Set(Int),
) -> List(Int) {
  buttons
  |> list.map(press_limited(value, _))
  |> list.unique
  |> list.filter(fn(next) { !set.contains(seen, next) })
}

pub fn part_two(buttons: List(Button)) -> Int {
  reachable_any(buttons) |> set.to_list |> int.sum
}
