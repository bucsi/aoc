import gleam/list
import gleam/string

import glearray

import helpers.{at}

pub type Item {
  Galaxy
  Empty
}

pub fn pt_1(input: String) {
  let array =
    input
    |> string.split("\n")
    |> list.map(string.to_graphemes)
    |> list.map(fn(row) {
      row
      |> list.map(fn(item) {
        case item {
          "." -> Empty
          "#" -> Galaxy
          _ -> panic
        }
      })
    })
    |> list.map(glearray.from_list)
    |> glearray.from_list

  let _col_length = glearray.length(array) - 1
  let _row_length = glearray.length(array |> at(0)) - 1
  // todo
  // let map =
  //   int.range(from: 0, to: col_length + 1, with: [], run: list.prepend) |> list.reverse
  //   |> list.fold(from: dict.new(), with: fn(map, col) {
  //     int.range(from: 0, to: row_length + 1, with: [], run: list.prepend) |> list.reverse
  //     |> list.fold(from: map, with: fn(map, row) {
  //       let item = array |> at(col) |> at(row)
  //       io.debug(item)
  //       dict.insert(map, #(col, row), item)
  //     })
  //   })
}

// fn create_empty_row(row_length) {
//   int.range(from: 0, to: row_length + 1, with: [], run: list.prepend) |> list.reverse
//   |> list.map(fn(_) { Empty })
//   |> glearray.from_list
// }

pub fn pt_2(_input: String) {
  0
}
