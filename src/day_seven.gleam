import advent.{Day}
import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option.{None}
import gleam/result
import gleam/string
import point

// Advent of Code 2026 - Day 7: Lava Flows
// Every instruction is a linear equation, so everything is solved as a system
// of equations.
// Part 1: the coordinates of the SHOVEL.
// Part 2: the coordinates of the location named X.

pub const day =
  Day(
    day: 7,
    parse: parse_instructions,
    part_a: shovel_location,
    expected_a: None,
    wrong_answers_a: [],
    part_b: part_two,
    expected_b: None,
    wrong_answers_b: [],
  )

pub type Point =
  #(Int, Int)

pub type Instruction {
  At(Point)
  Offset(from: String, by: Point)
  Between(String, String)
}

pub type Instructions =
  List(#(String, Instruction))

pub fn parse_instructions(input: String) -> Instructions {
  input
  |> string.split("\n")
  |> list.filter_map(fn(line) { parse_line(string.trim(line)) })
}

fn parse_line(line: String) -> Result(#(String, Instruction), Nil) {
  case string.split(line, " ") {
    [name, "is", "at", point] -> Ok(#(name, At(parse_point(point))))
    [name, "is", offset, "from", from] ->
      Ok(#(name, Offset(from, parse_point(offset))))
    [name, "is", "between", a, "and", b] -> Ok(#(name, Between(a, b)))
    _ -> Error(Nil)
  }
}

/// Parses `123,456`, `-2,+8` and the like; `int.parse` rejects a leading `+`.
fn parse_point(text: String) -> Point {
  let assert Ok(#(x, y)) = string.split_once(text, ",")
  #(to_int(x), to_int(y))
}

fn to_int(text: String) -> Int {
  let assert Ok(n) = case text {
    "+" <> digits -> int.parse(digits)
    _ -> int.parse(text)
  }
  n
}

// ---- Exact fractions -------------------------------------------------------

type Rat {
  Rat(num: Int, den: Int)
}

const zero = Rat(0, 1)

fn gcd(a: Int, b: Int) -> Int {
  case b {
    0 -> a
    _ -> gcd(b, a % b)
  }
}

fn rat(num: Int, den: Int) -> Rat {
  case num {
    0 -> zero
    _ -> {
      let sign = case den < 0 {
        True -> -1
        False -> 1
      }
      let g = gcd(int.absolute_value(num), int.absolute_value(den))
      Rat(sign * num / g, sign * den / g)
    }
  }
}

fn sub(a: Rat, b: Rat) -> Rat {
  rat(a.num * b.den - b.num * a.den, a.den * b.den)
}

fn add(a: Rat, b: Rat) -> Rat {
  rat(a.num * b.den + b.num * a.den, a.den * b.den)
}

fn mul(a: Rat, b: Rat) -> Rat {
  rat(a.num * b.num, a.den * b.den)
}

fn div(a: Rat, b: Rat) -> Rat {
  rat(a.num * b.den, a.den * b.num)
}

// ---- Linear system ---------------------------------------------------------

/// Coefficients per location, with the x and y results.
type Equation {
  Equation(coefficients: Dict(String, Rat), x: Rat, y: Rat)
}

fn term(equation: Equation, name: String, coefficient: Int) -> Equation {
  let current = dict.get(equation.coefficients, name) |> result.unwrap(zero)
  Equation(
    ..equation,
    coefficients: put(
      equation.coefficients,
      name,
      add(current, rat(coefficient, 1)),
    ),
  )
}

/// Store a coefficient, dropping the entry when it cancels out to zero.
fn put(coefficients: Dict(String, Rat), name: String, value: Rat) {
  case value == zero {
    True -> dict.delete(coefficients, name)
    False -> dict.insert(coefficients, name, value)
  }
}

fn empty_equation(x: Int, y: Int) -> Equation {
  Equation(dict.new(), rat(x, 1), rat(y, 1))
}

fn equation(instruction: #(String, Instruction)) -> Equation {
  case instruction {
    #(name, At(#(x, y))) -> empty_equation(x, y) |> term(name, 1)
    #(name, Offset(from, #(x, y))) ->
      empty_equation(x, y) |> term(name, 1) |> term(from, -1)
    #(name, Between(a, b)) ->
      empty_equation(0, 0) |> term(name, 2) |> term(a, -1) |> term(b, -1)
  }
}

/// `target - factor * other`
fn subtract_scaled(target: Equation, factor: Rat, other: Equation) -> Equation {
  let coefficients =
    dict.fold(other.coefficients, target.coefficients, fn(acc, name, value) {
      let current = dict.get(acc, name) |> result.unwrap(zero)
      put(acc, name, sub(current, mul(factor, value)))
    })
  Equation(
    coefficients,
    sub(target.x, mul(factor, other.x)),
    sub(target.y, mul(factor, other.y)),
  )
}

/// Solved equations, each stored under the location it solves.
type Solved =
  Dict(String, Equation)

fn absorb(solved: Solved, new: Equation) -> Solved {
  let reduced = replace_solved(solved, new)
  case dict.keys(reduced.coefficients) {
    // Nothing new: already known.
    [] -> solved
    [pivot, ..] -> add_row(solved, reduced, pivot)
  }
}

/// Replace the already-solved locations in `row` by their value.
fn replace_solved(solved: Solved, row: Equation) -> Equation {
  dict.fold(row.coefficients, row, fn(row, name, _) {
    case dict.get(solved, name), dict.get(row.coefficients, name) {
      Ok(solved_row), Ok(factor) -> subtract_scaled(row, factor, solved_row)
      _, _ -> row
    }
  })
}

/// Store `reduced` under `pivot` and remove `pivot` from the other rows.
fn add_row(solved: Solved, reduced: Equation, pivot: String) -> Solved {
  let normalised = normalise(reduced, pivot)
  solved
  |> dict.map_values(fn(_, row) { clear_pivot(row, pivot, normalised) })
  |> dict.insert(pivot, normalised)
}

/// Divide the row so that the coefficient of `pivot` becomes 1.
fn normalise(row: Equation, pivot: String) -> Equation {
  let assert Ok(factor) = dict.get(row.coefficients, pivot)
  Equation(
    dict.map_values(row.coefficients, fn(_, value) { div(value, factor) }),
    div(row.x, factor),
    div(row.y, factor),
  )
}

fn clear_pivot(row: Equation, pivot: String, normalised: Equation) -> Equation {
  case dict.get(row.coefficients, pivot) {
    Ok(factor) -> subtract_scaled(row, factor, normalised)
    Error(Nil) -> row
  }
}

fn solve(instructions: Instructions) -> Solved {
  instructions |> list.map(equation) |> list.fold(dict.new(), absorb)
}

/// Where `name` is, if the instructions pin it down to a single point.
pub fn locate(instructions: Instructions, name: String) -> Point {
  let assert Ok(row) = dict.get(solve(instructions), name)
  let assert 1 = dict.size(row.coefficients)
  let assert Rat(x, 1) = row.x
  let assert Rat(y, 1) = row.y
  #(x, y)
}

pub fn shovel_location(instructions: Instructions) -> String {
  locate(instructions, "SHOVEL") |> point.to_string
}

pub fn part_two(instructions: Instructions) -> String {
  locate(instructions, "X") |> point.to_string
}
