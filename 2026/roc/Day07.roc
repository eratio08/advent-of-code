import "./input/t07" as t07 : Str

Day07 :: {}.{
	p1 : Str -> (U32, U32)
	p1 = |input| {
		positions = find_positions(input)
		Dict.get(positions, "SHOVEL") ?? crash "no shovel found"
	}

	expect Day07.p1(t07) == (10185, 13797)

	p2 : Str => Dict(Str, (U32, U32))
	p2 = |input| find_positions(input)

	# draw! : Dict(Str, (U32, U32)) => {}
	# draw! = |positions| {
	# 	(xs_, ys_) = Dict.fold(positions, ([], []), |(xs, ys), _k, (x, y)| (List.prepend(xs, x), List.prepend(ys, y)))
	# 	x_max = List.max(xs_) ?? 0
	# 	x_min = List.min(xs_) ?? 0
	# 	y_max = List.max(ys_) ?? 0
	# 	y_min = List.min(ys_) ?? 0
	# 	dbg (x_max, y_max)
	#
	# 	for y in y_min..=y_max {
	# 		for x in x_min..=x_max {
	# 			echo!("Hello, World!\n")
	# 		}
	# 	}
	# }
}

Instruction := [At(Str, Coordinate), From(Str, Coordinate, Str), Between(Str, Str, Str)].{
	is_eq : _
	to_hash : _

	from_str : Str -> Instruction
	from_str = |str| match str {
		# X is at 123,456
		"${location} is at ${coords}" => At(location, Coordinate.from_str(coords))
		# Y is -2,+8 from X
		"${location} is ${coords} from ${rel_location}" => From(location, Coordinate.from_str(coords), rel_location)
		# Z is between X and Y
		"${location} is between ${location_1} and ${location_2}" => Between(location, location_1, location_2)
		_ => crash "Invalid instruction ${str}"
	}
	expect from_str("X is at 123,456") == At("X", Coordinate.from_str("123,456"))
	expect from_str("Y is -2,+8 from X") == From("Y", Coordinate.from_str("-2,+8"), "X")
	expect from_str("Z is between X and Y") == Between("Z", "X", "Y")
	expect from_str("C is -91,+60 from D") == From("C", Coordinate.from_str("-91,+60"), "D")

	name : Instruction -> Str
	name = |instr| match instr {
		At(p, _) => p
		From(p, _, _) => p
		Between(p, _, _) => p
	}
}

Coordinate := [Coords(U32, U32), Offset(I64, I64)].{
	is_eq : _
	to_hash : _

	from_str : Str -> Coordinate
	from_str = |str|
		match str |> Str.split_on(",") {
			["+${x_str}", y_str] => {
				x = I64.from_str("+${x_str}") ?? crash "invalid x"
				y = I64.from_str(y_str) ?? crash "invalid y"
				Offset(x, y)
			}
			["-${x_str}", y_str] => {
				x = I64.from_str("-${x_str}") ?? crash "invalid x"
				y = I64.from_str(y_str) ?? crash "invalid y"
				Offset(x, y)
			}
			[x_str, y_str] => {
				x = U32.from_str(x_str) ?? crash "invalid x"
				y = U32.from_str(y_str) ?? crash "invalid y"
				Coords(x, y)
			}
			_ => crash "Invalid coordinates ${str}"
		}
	expect Coordinate.from_str("123,456") == Coords(123, 456)
	expect Coordinate.from_str("-123,+456") == Offset(-123, 456)
	expect Coordinate.from_str("+123,-456") == Offset(123, -456)
}

parse_input : Str -> List(Instruction)
parse_input = |input| input
	|> Str.trim
	|> Str.split_on("\n")
	|> List.map(Instruction.from_str)

Graph : Dict(Str, Set(Instruction))

to_graph : List(Instruction) -> Graph
to_graph = |instrs| instrs
	|> List.fold(
		Dict.empty(),
		|acc, instr|
			match instr {
				At(a, _) => acc
					|> insert_edge(a, instr)
				From(a, _, b) => acc
					|> insert_edge(a, instr)
					|> insert_edge(b, instr)
				Between(a, b, c) => acc
					|> insert_edge(a, instr)
					|> insert_edge(b, instr)
					|> insert_edge(c, instr)
			},
	)
expect to_graph([
	At("X", Coordinate.from_str("123,456")),
	From("Y", Coordinate.from_str("+123,-456"), "X"),
	Between("Z", "X", "Y"),
]) == Dict.from_list([
	(
		"X",
		Set.from_list([
			At("X", Coordinate.from_str("123,456")),
			From("Y", Coordinate.from_str("+123,-456"), "X"),
			Between("Z", "X", "Y"),
		]),
	),
	(
		"Y",
		Set.from_list([
			From("Y", Coordinate.from_str("+123,-456"), "X"),
			Between("Z", "X", "Y"),
		]),
	),
	("Z", Set.from_list([Between("Z", "X", "Y")])),
])

insert_edge : Dict(Str, Set(Instruction)), Str, Instruction -> Dict(Str, Set(Instruction))
insert_edge = |dict, a, b| dict
	|> Dict.update(
		a,
		|e| match e {
			Err(_) => Ok(Set.single(b))
			Ok(es) => Ok(Set.insert(es, b))
		},
	)

bfs : Graph, Dict(Str, (U32, U32)), Set(Instruction), U32 -> Dict(Str, (U32, U32))
bfs = |graph, positions, to_visit, n| {
	# dbg "########### ${n.to_str()}"
	# dbg { positions: positions }
	# dbg { to_visit: to_visit }
	if Set.is_empty(to_visit) or n == 0 {
		positions
	} else {
		(next, positions_, repeat) = to_visit
			|> Set.fold(
				(Set.empty(), positions, Set.empty()),
				|(acc, poss, retry), inst| {
					# dbg inst

					match inst {
						At(p, Coords(x, y)) => (acc, Dict.insert(poss, p, (x, y)), retry)
						From(a, Offset(dx, dy), b) => {
							next_ = acc.union(Dict.get(graph, a) ?? Set.empty())

							match Dict.get(poss, b) {
								Err(_) => (next, poss, retry.insert(inst))
								Ok((x, y)) => {
									a_pos = (I64.to_u32_wrap(U32.to_i64(x) + dx), I64.to_u32_wrap(U32.to_i64(y) + dy))
									(next_, Dict.insert(poss, a, a_pos), retry)
								}
							}
						}
						Between(p, a, b) => {
							next_ = acc.union(Dict.get(graph, p) ?? Set.empty())
							match (Dict.get(poss, a), Dict.get(poss, b)) {
								(Ok((ax, ay)), Ok((bx, by))) => {
									poss_p = ((ax + bx) / 2, (ay + by) / 2)
									(next_, Dict.insert(poss, p, poss_p), retry)
								}
								(_, _) => (next, poss, retry.insert(inst))
							}
						}
						_ => crash ""
					}
				},
			)

		visited = Dict.keys(positions_) |> Set.from_list
			|> Set.join_map(
				|p| {
					Dict.get(graph, p) ?? Set.empty()
				},
			)
		to_visit_ = next.difference(visited).union(repeat)
		bfs(graph, positions_, to_visit_, n - 1)
	}
}

find_positions : Str -> Dict(Str, (U32, U32))
find_positions = |input| {
	instrs = parse_input(input)
	positions = instrs
		|> List.fold(
			Dict.empty(),
			|acc, inst| match inst {
				At(p, Coords(x, y)) => Dict.insert(acc, p, (x, y))
				_ => acc
			},
		)
	g = to_graph(instrs)
	bfs(g, positions, instrs |> Set.from_list, 10)
}
