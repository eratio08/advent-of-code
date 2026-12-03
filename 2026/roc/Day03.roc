t = {
	t0: { i: "#...#\n.....\n.....\n.....\n#...#", r: 1 },
	t1: { i: ".#..#\n.....\n.....\n.#..#\n.....", r: 1 },
	t2: { i: ".....\n.....\n.##..\n.##..\n.....", r: 1 },
	t3: { i: "#.###\n.##.#\n##.##\n.#.#.\n.##.#", r: 1 },
	t4: { i: "#.#.#\n.....\n#.#.#\n.....\n#.#.#", r: 5 },
	t5: { i: "#####\n#####\n#####\n#####\n#####", r: 30 },
}

Day03 :: {}.{
	p1 : Str -> U64
	p1 = |input| {
		g = Grid.create(input)
		g.data |> List.fold(0, |acc, c| acc + count_squares(c, g))
	}

	expect Day03.p1(t.t0.i) == t.t0.r
	expect Day03.p1(t.t1.i) == t.t1.r
	expect Day03.p1(t.t2.i) == t.t2.r
	expect Day03.p1(t.t3.i) == t.t3.r
	expect Day03.p1(t.t4.i) == t.t4.r
	expect Day03.p1(t.t5.i) == t.t5.r

	p2 : Str -> U64
	p2 = |input| {
		g = Grid.create(input)
		g.data |> List.fold(0, |acc, c| acc + count_square_rotated(c, g))
	}

	expect Day03.p2(t.t0.i) == 1
	expect Day03.p2("#######\n#######\n#######\n#######\n#######\n#######\n#######") == 196
}

Coordinate : (U64, U64)

Forrest : [Tree, NoTree]

Grid :: { h : U64, w : U64, data : List((Coordinate)), trees : Dict(Coordinate, Bool) }.{
	create : Str -> Grid
	create = |input| {
		lines = input |> Str.split_on("\n")
		h = List.len(lines)
		w = (lines.get(0) ?? "") |> Str.count_utf8_bytes
		data_list = lines
			|> List.fold_with_index(
				[],
				|acc, l, j| acc.concat(
					l
						|> Str.to_utf8
						|> List.map_with_index(|c, i| ((i, j), is_tree(c)))
						|> List.keep_if(|(_c, b)| b),
				),
			)
		trees = data_list |> Dict.from_list
		data = data_list |> List.map(|(c, _b)| c)

		{ h, w, data, trees }
	}
}

is_tree : U8 -> Bool
is_tree = |c| match c {
	'.' => False
	'#' => True
	_ => False
}

count_squares : Coordinate, Grid -> U64
count_squares = |c, g| {
	var $cnt = 0
	for s in 1..<g.h - c.0 {
		if is_square(c, (c.0 + s, c.1 + s), g) {
			$cnt = $cnt + 1
		}
	}
	$cnt
}

is_square : Coordinate, Coordinate, Grid -> Bool
is_square = |c1, c2, g| {
	d = U64.min(c2.0 - c1.0, c2.1 - c1.1)
	c3 = (c1.0 + d, c1.1)
	c4 = (c1.0, c1.1 + d)

	g.trees.contains(c2) and g.trees.contains(c3) and g.trees.contains(c4)
}

count_square_rotated : Coordinate, Grid -> U64
count_square_rotated = |c, g| {
	x = c.0
	y = c.1
	rows = g.h
	cols = g.w

	var $count = 0
	for v in 0..<(x + 1).min(rows - y) {
		for h in 1..<(cols - x).min(rows - y - v) {
			c2 = (x + h, y + v)
			c3 = (x - v, y + h)
			c4 = (x + h - v, y + v + h)

			if g.trees.contains(c2) and g.trees.contains(c3) and g.trees.contains(c4) {
				$count = $count + 1
			}
		}
	}
	$count
}
