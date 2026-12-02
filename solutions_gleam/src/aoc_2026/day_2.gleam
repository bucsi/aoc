import gleam/dict
import gleam/function
import gleam/int
import gleam/list
import gleam/order.{Eq, Gt, Lt}
import gleam/string
import helpers/extra_string

pub type Waypoint {
  Red
  Orange
  Yellow
  Green
  Blue
  Violet
}

fn waypoint_to_int(w: Waypoint) -> Int {
  case w {
    Red -> 0
    Orange -> 1
    Yellow -> 2
    Green -> 3
    Blue -> 4
    Violet -> 5
  }
}

fn int_to_waypoint(i: Int) -> Waypoint {
  case i % 6 {
    0 -> Red
    1 -> Orange
    2 -> Yellow
    3 -> Green
    4 -> Blue
    5 -> Violet

    _ -> panic as "i%6 was outside of 0..5"
  }
}

pub type State {
  State(current_position: Waypoint, total_distance: Int)
}

pub fn parse(input: String) -> List(Waypoint) {
  input
  |> string.split("")
  |> list.filter(extra_string.not_empty)
  |> list.map(fn(instruction) {
    case instruction {
      "r" -> Red
      "o" -> Orange
      "y" -> Yellow
      "g" -> Green
      "b" -> Blue
      "v" -> Violet

      _ ->
        panic as { "unexpected instruction in parsing: `" <> instruction <> "`" }
    }
  })
}

fn perform(instructions: List(Waypoint)) -> State {
  instructions
  |> list.fold(State(Red, 0), fn(state, next_waypoint) {
    let State(current_position, total_distance) = state
    let current_waypoint_int = waypoint_to_int(current_position)
    let next_waypoint_int = waypoint_to_int(next_waypoint)

    // echo #(#(current_position), next_waypoint, total_distance)
    // as "current, next, so far"

    case int.compare(current_waypoint_int, next_waypoint_int) {
      Eq -> State(next_waypoint, total_distance + 6)
      Lt ->
        State(
          next_waypoint,
          total_distance + { next_waypoint_int - current_waypoint_int },
        )
      Gt ->
        State(
          next_waypoint,
          total_distance
            + {
            6 - int.absolute_value(next_waypoint_int - current_waypoint_int)
          },
        )
    }
  })
}

pub fn pt_1(instructions: List(Waypoint)) {
  let final_state = instructions |> perform

  final_state.total_distance
}

pub fn pt_2(instructions: List(Waypoint)) {
  let final_state =
    instructions
    |> list.sort(fn(left, right) {
      let left = left |> waypoint_to_int |> part2_offset
      let right = right |> waypoint_to_int |> part2_offset

      int.compare(right, left)
    })
    |> perform

  final_state.total_distance
}

fn part2_offset(w: Int) {
  case w {
    0 -> 6
    other -> other
  }
}
