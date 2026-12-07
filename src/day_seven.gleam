import advent.{Day}
import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option.{None}
import gleam/result
import gleam/string
import point

// Advent of Code 2026 - Day 7: Lava Flows
// Locations are described absolutely, relative to another location, or as the
// midpoint of two others. Every instruction is a linear equation, and some
// locations can only be found by working backwards (a midpoint and one end
// give the other end), so the whole lot is solved as a system of equations.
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

/// `coefficients · locations = x, y`: the x and y coordinates share the same
/// coefficients, so each equation carries both right-hand sides.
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

fn equation(instruction: #(String, Instruction)) -> Equation {
  let empty = fn(x, y) { Equation(dict.new(), rat(x, 1), rat(y, 1)) }
  case instruction {
    #(name, At(#(x, y))) -> empty(x, y) |> term(name, 1)
    #(name, Offset(from, #(x, y))) ->
      empty(x, y) |> term(name, 1) |> term(from, -1)
    #(name, Between(a, b)) ->
      empty(0, 0) |> term(name, 2) |> term(a, -1) |> term(b, -1)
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

/// Rows in reduced form: each is keyed by its pivot location, whose
/// coefficient is 1 and which appears in no other row.
type Solved =
  Dict(String, Equation)

fn absorb(solved: Solved, new: Equation) -> Solved {
  // Replace every already-solved location by what it is known to equal.
  let reduced =
    dict.fold(new.coefficients, new, fn(row, name, _) {
      case dict.get(solved, name), dict.get(row.coefficients, name) {
        Ok(pivot_row), Ok(factor) -> subtract_scaled(row, factor, pivot_row)
        _, _ -> row
      }
    })
  case dict.keys(reduced.coefficients) {
    // Nothing new: a repeat of something already known.
    [] -> solved
    [pivot, ..] -> {
      let assert Ok(factor) = dict.get(reduced.coefficients, pivot)
      let normalised =
        Equation(
          dict.map_values(reduced.coefficients, fn(_, value) {
            div(value, factor)
          }),
          div(reduced.x, factor),
          div(reduced.y, factor),
        )
      solved
      |> dict.map_values(fn(_, row) {
        case dict.get(row.coefficients, pivot) {
          Ok(f) -> subtract_scaled(row, f, normalised)
          Error(Nil) -> row
        }
      })
      |> dict.insert(pivot, normalised)
    }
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
