import advent.{Day}
import gleam/float
import gleam/int
import gleam/list
import gleam/option.{None}
import gleam/result
import gleam/string

// Advent of Code 2026 - Day 8: Word Pass
// Part 1: the password, read from the extended string.
// Part 2: same, but with the start moved 100000000000000 letters further.

pub const day =
  Day(
    day: 8,
    parse: parse_setup,
    part_a: part_one,
    expected_a: None,
    wrong_answers_a: [],
    part_b: part_two,
    expected_b: None,
    wrong_answers_b: [],
  )

pub type Setup {
  Setup(seed: String, start: Int, length: Int)
}

pub fn parse_setup(input: String) -> Setup {
  let assert [seed_line, start_line, length_line] =
    input
    |> string.trim
    |> string.split("\n")
    |> list.map(string.trim)

  let assert "Seed: " <> seed = seed_line
  let assert "Password start: " <> start_text = start_line
  let assert "Password length: " <> length_text = length_line
  let assert Ok(start) = int.parse(start_text)
  let assert Ok(length) = int.parse(length_text)

  Setup(seed: seed, start: start, length: length)
}

/// Copy `step` letters from the `step`th one, reversed, at the end.
fn extend_once(text: String, step: Int) -> String {
  let copied = string.slice(text, step - 1, step)
  text <> reverse(copied)
}

fn reverse(text: String) -> String {
  text
  |> string.to_graphemes
  |> list.reverse
  |> string.concat
}

/// Extend until the string is at least `target_length` long.
fn extend_until(text: String, step: Int, target_length: Int) -> String {
  case string.length(text) >= target_length {
    True -> text
    False -> extend_until(extend_once(text, step), step + 1, target_length)
  }
}

pub fn password(setup: Setup) -> String {
  // start is 1-based, so the last letter needed is at start + length - 1
  let last_letter = setup.start + setup.length - 1
  let extended = extend_until(setup.seed, 1, last_letter)
  string.slice(extended, setup.start - 1, setup.length)
}

pub fn part_one(setup: Setup) -> String {
  password(setup)
}

// ---- Part 2 ----------------------------------------------------------------

const part_two_offset = 100_000_000_000_000

/// Length of the string after `step` steps.
fn length_after(seed_length: Int, step: Int) -> Int {
  seed_length + step * { step + 1 } / 2
}

/// The step that wrote the letter at `position`.
fn writing_step(seed_length: Int, position: Int) -> Int {
  // rough guess with a square root, adjust_step fixes it
  let missing = position - seed_length + 1
  let root = int.square_root(2 * missing) |> result.unwrap(1.0)
  let guess = int.max(float.round(root), 1)
  adjust_step(seed_length, position, guess)
}

fn adjust_step(seed_length: Int, position: Int, step: Int) -> Int {
  case step_too_small(seed_length, position, step) {
    True -> adjust_step(seed_length, position, step + 1)
    False ->
      case step_too_big(seed_length, position, step) {
        True -> adjust_step(seed_length, position, step - 1)
        False -> step
      }
  }
}

/// Is the string still too short to contain `position` after this step?
fn step_too_small(seed_length: Int, position: Int, step: Int) -> Bool {
  length_after(seed_length, step) <= position
}

/// Did the step before already reach `position`?
fn step_too_big(seed_length: Int, position: Int, step: Int) -> Bool {
  step > 1 && length_after(seed_length, step - 1) > position
}

/// Position the letter at `position` was copied from.
fn copied_from(seed_length: Int, position: Int) -> Int {
  let step = writing_step(seed_length, position)
  let written_before = length_after(seed_length, step - 1)
  let index_in_step = position - written_before
  2 * step - 2 - index_in_step
}

fn letter_at(seed: String, position: Int) -> String {
  let seed_length = string.length(seed)
  case position < seed_length {
    True -> string.slice(seed, position, 1)
    False -> letter_at(seed, copied_from(seed_length, position))
  }
}

/// Read `remaining` letters starting at `position`.
fn read_letters(
  seed: String,
  position: Int,
  remaining: Int,
  password: String,
) -> String {
  case remaining {
    0 -> password
    _ -> {
      let password = password <> letter_at(seed, position)
      read_letters(seed, position + 1, remaining - 1, password)
    }
  }
}

pub fn password_far(setup: Setup, extra_start: Int) -> String {
  let first_position = setup.start + extra_start - 1
  read_letters(setup.seed, first_position, setup.length, "")
}

pub fn part_two(setup: Setup) -> String {
  password_far(setup, part_two_offset)
}
