import gleam/int

/// Formats a point the way the puzzle answers want it: `x,y`.
pub fn to_string(point: #(Int, Int)) -> String {
  int.to_string(point.0) <> "," <> int.to_string(point.1)
}
