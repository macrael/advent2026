import day03
import gleam/io

pub fn main() {
  io.println("Hello from advent2026!" <> foo())

  let res = day03.day01_1()
  echo res
}

pub fn foo() -> String {
  "hello"
}
