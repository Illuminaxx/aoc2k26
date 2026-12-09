import day_eight
import day_five
import day_four
import day_nine
import day_seven
import day_six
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

pub fn day_five_example_test() {
  let buttons = day_five.parse_buttons("[9] [*9] [/2] [1->9] [oct] [bksp]")
  assert day_five.sum_reachable(buttons) == 4268
}

pub fn day_five_part_two_example_test() {
  let buttons = day_five.parse_buttons("[9] [*9] [/2] [1->9] [oct] [bksp]")
  assert day_five.part_two(buttons) == 35_332_647
}

pub fn day_six_example_test() {
  let lights =
    day_six.parse_wires("7-8\n6-9,8\n1-4,6\n5-7,6,2\n9-2,4\n3-1\n8-3")
  assert day_six.middle_light(lights) == 6
}

pub fn day_six_part_two_example_test() {
  let lights =
    day_six.parse_wires("7-8\n6-9,8\n1-4,6\n5-7,6,2\n9-2,4\n3-1\n8-3")
  assert day_six.locate(
      lights,
      [#(1, #(11, 20)), #(2, #(10, 22)), #(3, #(12, 20))],
      7,
    )
    == #(12, 22)
}

pub fn day_seven_example_test() {
  let instructions =
    day_seven.parse_instructions(
      "A is at 10606,13707\nB is +17,-161 from A\nC is -91,+60 from D\nE is at 10379,13888\nG is +0,-0 from H\nSHOVEL is between F and C\nF is at 9960,13817\nD is between E and B",
    )
  assert day_seven.locate(instructions, "B") == #(10_623, 13_546)
  assert day_seven.locate(instructions, "D") == #(10_501, 13_717)
  assert day_seven.shovel_location(instructions) == "10185,13797"
}

pub fn day_seven_backwards_test() {
  // C is never described directly; it follows from A and the midpoint B.
  let instructions =
    day_seven.parse_instructions(
      "A is at 0,0\nB is between A and C\nB is +5,-3 from A\nD is -1,+1 from C",
    )
  assert day_seven.locate(instructions, "C") == #(10, -6)
  assert day_seven.locate(instructions, "D") == #(9, -5)
}

pub fn day_eight_example_test() {
  let setup = day_eight.Setup(seed: "abcde", start: 60, length: 8)
  assert day_eight.password(setup) == "dceacbed"
}

pub fn day_eight_part_two_example_test() {
  let setup = day_eight.Setup(seed: "abcde", start: 60, length: 8)
  assert day_eight.password_far(setup, 100_000_000_000_000) == "edebcaac"
}

// The fast method must agree with the brute-force one when both can run.
pub fn day_eight_methods_agree_test() {
  let setup = day_eight.Setup(seed: "wjckrnfd", start: 1676, length: 16)
  assert day_eight.password_far(setup, 0) == day_eight.password(setup)
}

fn print_time(board: String) -> Int {
  board |> day_nine.parse_board |> day_nine.total_print_time
}

pub fn day_nine_examples_test() {
  assert print_time("...#..\n......\nF...F.\nL..7..\n......\n...#..") == 290_521
  assert print_time("F-7\n|#|\nL-J") == 50_104
  assert print_time(
      "..........\n.|.F..|...\n..|....-..\n...L.F-..J\nL...#...-.\n.....-...|\n..7#L..|..\n|.........\n..||..-.-.\n..........",
    )
    == 1_853_455
}

fn repaired_print_time(board: String) -> Int {
  board |> day_nine.parse_board |> day_nine.total_repaired_print_time
}

pub fn day_nine_part_two_examples_test() {
  assert repaired_print_time("...#..\n......\nF...F.\nL..7..\n......\n...#..")
    == 662_985
  assert repaired_print_time(
      "..........\n.|.F..|...\n..|....-..\n...L.F-..J\nL...#...-.\n.....-...|\n..7#L..|..\n|.........\n..||..-.-.\n..........",
    )
    == 2_663_193
}
