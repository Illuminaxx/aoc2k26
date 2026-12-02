import day_two
import gleeunit

pub fn main() -> Nil {
  gleeunit.main()
}

// gleeunit test functions end in `_test`
pub fn hello_world_test() {
  let name = "Joe"
  let greeting = "Hello, " <> name <> "!"

  assert greeting == "Hello, Joe!"
}

pub fn day_two_examples_test() {
  assert day_two.total_distance("obbvb") == 16
  assert day_two.total_distance("roygbv") == 11
  assert day_two.total_distance("vbgyor") == 30
  assert day_two.total_distance("vvvvvv") == 35
}

pub fn day_two_part_two_examples_test() {
  assert day_two.max_distance("rybryb") == 32
  assert day_two.max_distance("vrvbvg") == 33
  assert day_two.max_distance("groovyyoyo") == 55
  assert day_two.max_distance("roygbvroygbvroygbv") == 103
}
