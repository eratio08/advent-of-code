test_inputs = {
	t0: { i: "obbvb", r: 16 },
	t1: { i: "roygbv", r: 11 },
	t2: { i: "vbgyor", r: 30 },
	t3: { i: "vvvvvv", r: 35 },
}

test_inputs_p2 = {
	t0: { i: "rybryb", n: "rrbbyy", r: 32 },
}

Day02 :: {}.{
	p1 : Str -> I64
	p1 = |input| input
		|> get_input
		|> List.fold({ sum: 0, last: Red(1) }, sum)
		|> (|r| r.sum)

	expect Day02.p1(test_inputs.t0.i) == test_inputs.t0.r
	expect Day02.p1(test_inputs.t1.i) == test_inputs.t1.r
	expect Day02.p1(test_inputs.t2.i) == test_inputs.t2.r
	expect Day02.p1(test_inputs.t3.i) == test_inputs.t3.r

	p2 : Str -> I64
	p2 = |input| input
		|> get_input
		|> sort_by_distance
		|> List.fold({ sum: 0, last: Red(1) }, sum)
		|> (|r| r.sum)

	expect Day02.p2(test_inputs_p2.t0.i) == test_inputs_p2.t0.r
}

Color : [Red(I8), Orange(I8), Yellow(I8), Green(I8), Blue(I8), Violet(I8)]

sum =
	|acc, c|
		{
			sum: acc.sum + distance(acc.last, c).to_i64(),
			last: c,
		}

get_input : Str -> List(Color)
get_input = |str| str.trim().to_utf8()
	|> List.map_try(
		|d| match d {
			114 => Ok(Red(1))
			111 => Ok(Orange(2))
			121 => Ok(Yellow(3))
			103 => Ok(Green(4))
			98 => Ok(Blue(5))
			118 => Ok(Violet(6))
			_ => Err(Unknown)
		},
	)
	|> Try.ok_or([])

distance : Color, Color -> I8
distance = |c1, c2|
	match get_num(c2).minus(get_num(c1)).mod_by(6) {
		0 => 6
		n => n
	}

get_num : Color -> I8
get_num = |c| match c {
	Red(n) => n
	Orange(n) => n
	Yellow(n) => n
	Green(n) => n
	Blue(n) => n
	Violet(n) => n
}

to_map : List(Color) -> Dict(Color, U64)
to_map = |l| l
	|> List.fold(
		Dict.empty(),
		|acc, c| acc
			|> Dict.update(
				c,
				|v| match v {
					Err(_) => Ok(1)
					Ok(n) => Ok(n + 1)
				},
			),
	)

sort_by_distance : List(Color) -> List(Color)
sort_by_distance = |cs| {
	m = cs |> to_map
	[Red(1), Violet(6), Blue(5), Green(4), Yellow(3), Orange(2)]
		|> List.fold(
			[],
			|acc, c| {
				n = m |> Dict.get(c) ?? 0
				acc |> List.concat(List.repeat(c, n))
			},
		)
}
