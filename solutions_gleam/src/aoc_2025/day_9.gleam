import gleam/dict
import gleam/int
import gleam/list
import gleam/string
import helpers/unsafe_int
import helpers/unsafe_list
import helpers/unsafe_result

import helpers.{Coord, get_x, get_y}

fn build_coord(from: List(Int)) -> helpers.Coord(Int) {
  let assert [x, y] = from
  Coord(x, y)
}

pub fn parse(input: String) {
  use line <- list.map(string.split(input, "\n"))
  {
    use number <- list.map(string.split(line, ","))
    number |> unsafe_int.parse
  }
  |> build_coord
}

pub fn pt_1(input: List(helpers.Coord(Int))) {
  use max_area, #(a, b) <- list.fold(list.combination_pairs(input), 0)
  case { rectangle_side_a(a, b) + 1 } * { rectangle_side_b(a, b) + 1 } {
    area if area > max_area -> area
    _ -> max_area
  }
}

pub fn rectangle_side_a(p: helpers.Coord(Int), q: helpers.Coord(Int)) {
  int.absolute_value(p.x - q.x)
}

pub fn rectangle_side_b(p: helpers.Coord(Int), q: helpers.Coord(Int)) {
  int.absolute_value(p.y - q.y)
}

pub fn pt_2(input: List(helpers.Coord(Int))) {
  let min_x = input |> list.map(get_x) |> unsafe_list.reduce(int.min)
  let max_x = input |> list.map(get_x) |> unsafe_list.reduce(int.max)
  let min_y = input |> list.map(get_y) |> unsafe_list.reduce(int.min)
  let max_y = input |> list.map(get_y) |> unsafe_list.reduce(int.max)

  echo "building tilemap..."
  let tilemap =
    build_tilemap(min_x, max_x, min_y, max_y)
    |> add_red_tiles(input)
    |> add_green_tiles_vertical(min_x, max_x, min_y, max_y)
    |> add_green_tiles_horizontal(min_x, max_x, min_y, max_y)

  echo "tilemap built."

  use max_area, #(p, q) <- list.fold(list.combination_pairs(input), 0)
  case
    { rectangle_side_a(p, q) + 1 } * { rectangle_side_b(p, q) + 1 },
    get_rectangle_cells(tilemap, p, q) |> list.all(validate_pt2)
  {
    area, True if area > max_area -> area

    _, _ -> max_area
  }
}

fn get_rectangle_cells(
  tilemap: dict.Dict(helpers.Coord(Int), a),
  p: helpers.Coord(Int),
  q: helpers.Coord(Int),
) -> List(#(helpers.Coord(Int), Result(a, Nil))) {
  let x_start = min_x(p, q)
  let x_end = max_x(p, q)
  let y_start = min_y(p, q)
  let y_end = max_y(p, q)

  {
    use x <- list.map(
      int.range(from: x_start, to: x_end + 1, with: [], run: list.prepend)
      |> list.reverse,
    )
    use y <- list.map(
      int.range(from: y_start, to: y_end + 1, with: [], run: list.prepend)
      |> list.reverse,
    )
    #(Coord(x, y), tilemap |> dict.get(Coord(x, y)))
  }
  |> list.flatten
}

fn validate_pt2(item) {
  let #(_coord, tile) = item
  case tile {
    Ok(Green) | Ok(Red) -> True
    _ -> False
  }
}

pub type Tile {
  White
  Red
  Green
}

fn add_green_tiles_vertical(tilemap, row_start, row_end, col_start, col_end) {
  let list_of_tiles_horizontal = {
    use row <- list.map(
      int.range(from: row_start, to: row_end + 1, with: [], run: list.prepend)
      |> list.reverse,
    )
    use col <- list.map(
      int.range(from: col_start, to: col_end + 1, with: [], run: list.prepend)
      |> list.reverse,
    )
    #(
      Coord(row, col),
      tilemap |> dict.get(Coord(row, col)) |> unsafe_result.unwrap,
    )
  }

  list_of_tiles_horizontal
  |> list.map(list.chunk(_, fn(tpl) { tpl.1 }))
  |> list.map(drop_white_tiles)
  |> list.flatten
  |> list.flatten
  |> list.fold(tilemap, fn(tilemap, tpl) {
    let #(coord, tile) = tpl
    case tile {
      Red | Green -> tilemap
      White -> tilemap |> dict.insert(coord, Green)
    }
  })
}

fn add_green_tiles_horizontal(tilemap, row_start, row_end, col_start, col_end) {
  let list_of_tiles_horizontal = {
    use col <- list.map(
      int.range(from: col_start, to: col_end + 1, with: [], run: list.prepend)
      |> list.reverse,
    )
    use row <- list.map(
      int.range(from: row_start, to: row_end + 1, with: [], run: list.prepend)
      |> list.reverse,
    )
    #(
      Coord(row, col),
      tilemap |> dict.get(Coord(row, col)) |> unsafe_result.unwrap,
    )
  }

  list_of_tiles_horizontal
  |> list.map(list.chunk(_, fn(tpl) { tpl.1 }))
  |> list.map(drop_white_tiles)
  |> list.flatten
  |> list.flatten
  |> list.fold(tilemap, fn(tilemap, tpl) {
    let #(coord, tile) = tpl
    case tile {
      Red | Green -> tilemap
      White -> tilemap |> dict.insert(coord, Green)
    }
  })
}

fn drop_white_tiles(tiles: List(List(#(helpers.Coord(Int), Tile)))) {
  tiles
  |> list.drop_while(fn(tiles) {
    tiles |> list.map(fn(tpl) { tpl.1 }) |> list.all(helpers.eq(_, White))
  })
  |> list.reverse()
  |> list.drop_while(fn(tiles) {
    tiles |> list.map(fn(tpl) { tpl.1 }) |> list.all(helpers.eq(_, White))
  })
  |> list.reverse()
}

fn add_red_tiles(tilemap, red_tiles) {
  red_tiles
  |> list.fold(tilemap, fn(tilemap, tile) { tilemap |> dict.insert(tile, Red) })
}

fn build_tilemap(row_start, row_end, col_start, col_end) {
  use tilemap, row <- list.fold(
    int.range(from: row_start, to: row_end + 1, with: [], run: list.prepend)
      |> list.reverse,
    dict.new(),
  )
  use tilemap, col <- list.fold(
    int.range(from: col_start, to: col_end + 1, with: [], run: list.prepend)
      |> list.reverse,
    tilemap,
  )
  tilemap |> dict.insert(Coord(row, col), White)
}

fn min_x(left: helpers.Coord(Int), right: helpers.Coord(Int)) {
  left.x |> int.min(right.x)
}

fn min_y(left: helpers.Coord(Int), right: helpers.Coord(Int)) {
  left.y |> int.min(right.y)
}

fn max_x(left: helpers.Coord(Int), right: helpers.Coord(Int)) {
  left.x |> int.max(right.x)
}

fn max_y(left: helpers.Coord(Int), right: helpers.Coord(Int)) {
  left.y |> int.max(right.y)
}
