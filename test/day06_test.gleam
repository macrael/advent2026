import day06

const test1in =
  "7-8
6-9,8
1-4,6
5-7,6,2
9-2,4
3-1
8-3"

// 4--9--2
// |    |    |
// 1--6--5
// |    |    |
// 3--8--7

// a  b  c  d
// e  f   g  h
// i   j   k   l
// m n  o  p

const my_test_in =
  "a-b,e
b-c,f
c-d,g
d-h
e-f,i
f-g,j
g-h,k
h-l
i-j,m
j-k,n
k-l,o
l-p
m-n
n-o
o-p"

pub fn day06_1() {
  assert day06.find_middle_node(test1in) == Ok("6")
}

pub fn day06_2() {
  assert day06.find_rotated_node(my_test_in) == Ok("6")
}
