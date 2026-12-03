import gleam/bool
import gleam/dict
import gleam/int
import gleam/list
import gleam/result
import gleam/set
import helpers

pub type Cell {
  Tree
  Empty
}

pub fn parse(input: String) -> List(helpers.Coord(Int)) {
  let helpers.GridResult(grid:, ..) =
    input
    |> helpers.parse_grid("\n", "", fn(cell) {
      case cell {
        "#" -> Tree
        "." -> Empty

        _ -> panic as { "unexpected cell: `" <> cell <> "`" }
      }
    })

  grid
  |> dict.filter(fn(_coord, cell) {
    case cell {
      Tree -> True
      _ -> False
    }
  })
  |> dict.keys
}

pub fn pt_1(trees: List(helpers.Coord(Int))) -> Int {
  let trees_set = trees |> set.from_list
  trees
  |> list.fold(0, fn(acc, coord) {
    let same_row_trees =
      trees
      |> list.filter(fn(candidate_coord) {
        case candidate_coord {
          helpers.Coord(x, y) if x == coord.x -> True

          _ -> False
        }
      })

    {
      same_row_trees
      |> list.map(fn(top_right) {
        let top_left = coord
        use <- bool.guard(when: top_right.y <= top_left.y, return: 0)

        let side = horizontal_distance(left: top_left, right: top_right)
        use <- bool.guard(when: result.is_error(side), return: 0)
        let assert Ok(side) = side

        let bottom_left = top_left |> shift_down(by: side)
        let bottom_right = top_right |> shift_down(by: side)

        case
          trees_set |> set.contains(bottom_right),
          trees_set |> set.contains(bottom_left)
        {
          True, True -> 1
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

pub fn pt_2(trees: List(helpers.Coord(Int))) -> a {
  todo as "part 2 not implemented"
}
