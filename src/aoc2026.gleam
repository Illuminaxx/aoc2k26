import advent
import day_one
import day_two

pub fn main() -> Nil {
  advent.year(2026)
  |> advent.timed
  |> advent.add_day(day_one.day)
  |> advent.add_day(day_two.day)
  |> advent.add_padding_days(up_to: 12)
  |> advent.run
}
