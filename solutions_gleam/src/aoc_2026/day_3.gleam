import gleam/bool
import gleam/dict
import gleam/int
import gleam/list
import gleam/result
import helpers

pub type Cell {
  Tree
  Empty
}

pub fn pt_1(input: String) -> Int {
  let helpers.GridResult(grid:, ..) =
    input
    |> helpers.parse_grid("\n", "", fn(cell) {
      case cell {
        "#" -> Tree
        "." -> Empty

        _ -> panic as { "unexpected cell: `" <> cell <> "`" }
      }
    })

  let trees_only =
    grid
    |> dict.filter(fn(_coord, cell) {
      case cell {
        Tree -> True
        _ -> False
      }
    })

  trees_only
  |> dict.fold(0, fn(acc, coord, _cell) {
    let same_row_trees =
      trees_only
      |> dict.filter(fn(candidate_coord, _cell) {
        case candidate_coord {
          helpers.Coord(x, y) if x == coord.x -> True

          _ -> False
        }
      })

    {
      same_row_trees
      |> dict.keys
      |> list.map(fn(top_right) {
        let top_left = coord
        use <- bool.guard(when: top_right.y <= top_left.y, return: 0)

        let side = horizontal_distance(left: top_left, right: top_right)
        use <- bool.guard(when: result.is_error(side), return: 0)
        let assert Ok(side) = side

        let bottom_left = top_left |> shift_down(by: side)
        let bottom_right = top_right |> shift_down(by: side)

        case
          trees_only |> dict.get(bottom_right),
          trees_only |> dict.get(bottom_left)
        {
          Ok(_), Ok(_) -> 1
          _, _ -> 0
        }
      })
      |> int.sum
    }
    + acc
  })
}

pub fn horizontal_distance(
  left p: helpers.Coord(Int),
  right q: helpers.Coord(Int),
) -> Result(Int, Nil) {
  case q.y - p.y {
    distance if distance > 0 -> Ok(distance)
    _ -> Error(Nil)
  }
}

pub fn shift_down(
  point p: helpers.Coord(Int),
  by amount: Int,
) -> helpers.Coord(Int) {
  helpers.Coord(..p, x: p.x + amount)
}

pub fn pt_2(input: String) -> a {
  todo as "part 2 not implemented"
}
