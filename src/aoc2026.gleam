import advent
import day_four
import day_one
import day_three
import day_two

pub fn main() -> Nil {
  advent.year(2026)
  |> advent.timed
  |> advent.add_day(day_one.day)
  |> advent.add_day(day_two.day)
  |> advent.add_day(day_three.day)
  |> advent.add_day(day_four.day)
  |> advent.add_padding_days(up_to: 12)
  |> advent.run
}
