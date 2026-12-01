import gleam/dict
import gleam/function
import gleam/int
import gleam/list
import gleam/string
import helpers/unsafe_int
import helpers/unsafe_result

pub fn parse(input: String) -> List(Int) {
  input
  |> string.split("\n")
  |> list.filter(fn(s) { s != "" })
  |> list.map(unsafe_int.parse)
}

pub fn pt_1(input: List(Int)) -> Int {
  input
  |> list.group(function.identity)
  |> dict.map_values(fn(_i, occurences) { occurences |> list.length })
  |> echo as "counts"
  |> dict.to_list
  |> list.sort(fn(left, right) {
    right.1
    |> int.compare(left.1)
  })
  |> echo as "sorted"
  |> list.take(3)
  |> echo as "top3"
  |> list.map(fn(tpl) { tpl.0 |> echo })
  |> list.reduce(int.multiply)
  |> unsafe_result.unwrap
}

pub fn pt_2(input: List(Int)) -> a {
  todo as "part 2 not implemented"
}
