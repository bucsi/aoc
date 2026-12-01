import gleam/dict
import gleam/function
import gleam/int
import gleam/list
import gleam/string
import helpers/extra_string
import helpers/unsafe_int
import helpers/unsafe_result

pub type ID {
  ID(value: Int, occurences: Int)
}

pub fn parse(input: String) -> List(ID) {
  input
  |> string.split("\n")
  |> list.filter(extra_string.not_empty)
  |> list.map(unsafe_int.parse)
  |> list.group(function.identity)
  |> dict.map_values(fn(_key, occurences) { occurences |> list.length })
  |> dict.to_list
  |> list.map(fn(tpl) { ID(tpl.0, tpl.1) })
}

pub fn pt_1(input: List(ID)) -> Int {
  input
  |> list.sort(fn(left, right) {
    right.occurences
    |> int.compare(left.occurences)
  })
  |> first_3_multiplied
}

pub fn pt_2(input: List(ID)) -> Int {
  input
  |> list.sort(fn(left, right) {
    left.occurences
    |> int.compare(right.occurences)
  })
  |> first_3_multiplied
}

fn first_3_multiplied(input: List(ID)) -> Int {
  input
  |> list.take(3)
  |> list.map(fn(id) { id.value })
  |> list.reduce(int.multiply)
  |> unsafe_result.unwrap
}
