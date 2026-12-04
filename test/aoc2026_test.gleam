import day_four
import day_three
import day_two
import gleam/list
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

fn squares(map: String) -> Int {
  map |> day_three.parse_trees |> day_three.count_squares
}

pub fn day_three_examples_test() {
  assert squares("#...#\n.....\n.....\n.....\n#...#") == 1
  assert squares(".##..\n.##..\n.....\n#.###\n.##.#") == 1
  assert squares("#..#\n.##.\n.##.\n#..#") == 2
  assert squares("#.#.#\n.....\n#.#.#\n.....\n#.#.#") == 5
  assert squares("#####\n#####\n#####\n#####\n#####") == 30
}

fn rotated(map: String) -> Int {
  map |> day_three.parse_trees |> day_three.count_rotated_squares
}

pub fn day_three_part_two_examples_test() {
  assert rotated("#...#\n.....\n.....\n.....\n#...#") == 1
  assert rotated(".#...\n....#\n.....\n#....\n...#.") == 1
  assert rotated("..#..\n.....\n#...#\n.....\n..#..") == 1
  assert rotated(
      "....#..\n.......\n#......\n.......\n......#\n.......\n..#....",
    )
    == 1
  assert rotated(
      "#..#..#\n.......\n.......\n#..#..#\n.......\n.......\n#..#..#",
    )
    == 6
  assert rotated(
      "..#....\n....#..\n.#....#\n...#...\n#....#.\n..#....\n....#..",
    )
    == 6
  assert rotated("#.###\n.##.#\n##.##\n.#.#.\n.##.#") == 5
  assert rotated(
      "#######\n#######\n#######\n#######\n#######\n#######\n#######",
    )
    == 196
}

pub fn day_four_examples_test() {
  let barcodes =
    day_four.parse_barcodes(
      "rgbrgbrgbr\n?rv\no??v???y\n??bg?v??\n??b?????\n???",
    )
  assert list.map(barcodes, day_four.min_instructions) == [3, 2, 5, 4, 1, 1]
  assert day_four.total_instructions(barcodes) == 16
}

pub fn day_four_part_two_example_test() {
  let barcode =
    day_four.parse_barcodes(
      "rro??\n?g\n?g???\n??r?????\n??g?\n??\nyy?v?o\n???v\nb?g??\n?y??v?or\n????r?o\n??\n?????\n?r??v?r",
    )
  assert day_four.part_two(barcode) == 16
}
