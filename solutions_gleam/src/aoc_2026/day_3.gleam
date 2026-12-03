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

pub fn shift(
  point p: helpers.Coord(Int),
  right x: Int,
  down y: Int,
) -> helpers.Coord(Int) {
  helpers.Coord(p.x + x, p.y + y)
}

pub fn vector_to(
  from p: helpers.Coord(Int),
  to q: helpers.Coord(Int),
) -> Result(helpers.Coord(Int), Nil) {
  case q.x - p.x, q.y - p.y {
    dx, dy if dx > 0 && dy > 0 -> Ok(helpers.Coord(dx, dy))
    _, _ -> Error(Nil)
  }
}

pub fn pt_2(trees: List(helpers.Coord(Int))) -> Int {
  let aligned_squares = pt_1(trees)
  let trees_set = set.from_list(trees)

  let rotated_squares =
    trees
    |> list.map(fn(tree) {
      let top_left = tree
      trees
      |> list.map(fn(tree) {
        let top_right = tree
        let distance = top_left |> vector_to(top_right)
        use <- bool.guard(when: result.is_error(distance), return: 0)
        let assert Ok(helpers.Coord(dx, dy)) = distance

        let bottom_left_candidate = top_left |> shift(dy, -dx)
        let bottom_right_candidate = top_right |> shift(dy, -dx)

        let topper_left_candidate = top_left |> shift(-dy, dx)
        let topper_right_candidate = top_right |> shift(-dy, dx)

        let res = case
          bottom_left_candidate |> set.contains(trees_set, _),
          bottom_right_candidate |> set.contains(trees_set, _),
          False && topper_left_candidate |> set.contains(trees_set, _),
          False && topper_right_candidate |> set.contains(trees_set, _)
        {
          True, True, True, True -> 2
          True, True, _, _ | _, _, True, True -> 1
          _, _, _, _ -> 0
        }

        res
        // case res {
        //   0 -> 0
        //   other -> {
        //     echo #(
        //       top_left,
        //       top_right,
        //       bottom_left_candidate,
        //       bottom_right_candidate,
        //     )
        //     echo #(
        //       top_left,
        //       top_right,
        //       topper_left_candidate,
        //       topper_left_candidate,
        //     )

        //     other
        //   }
        // }
      })
      |> int.sum
    })
    |> int.sum

  aligned_squares + rotated_squares
}
