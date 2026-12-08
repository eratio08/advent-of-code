import "./input/t08" as t08 : Str

Day08 :: {}.{
	p1 : Str -> Str
	p1 = |input| {
		params = parse_input(input)
		extend(params.seed, params.start)
			|> Str.to_utf8
			|> List.drop_first(params.start - 1)
			|> List.take_first(params.length)
			|> Str.from_utf8_lossy
	}

	expect Day08.p1(t08) == "dceacbed"

	p2 : Str -> Str
	p2 = |_input| {
		""
	}

	expect Day08.p2(t08) == ""
}

Parameters : { seed : Str, start : U64, length : U64 }

parse_input : Str -> Parameters
parse_input = |input| input |> Str.trim |> Str.split_on("\n")
	|> List.fold(
		{ seed: "", start: 0, length: 0 },
		|acc, line| match line {
			"Seed: ${seed}" => { ..acc, seed }
			"Password start: ${start}" => { ..acc, start: U64.from_str(start) ?? 0 }
			"Password length: ${length}" => { ..acc, length: U64.from_str(length) ?? 0 }
			_ => acc
		},
	)

expect parse_input(t08) == { seed: "abcde", start: 60, length: 8 }

extend : Str, U64 -> Str
extend = |
	seed,
	length,
| {
	var $pw = Str.to_utf8(seed)
	var $n = 0
	while List.len($pw) < length + 1 {
		extension = $pw |> List.drop_first($n) |> List.take_first($n + 1) |> List.rev
		$pw = List.concat($pw, extension)
		$n = $n + 1
	}
	$pw |> Str.from_utf8_lossy
}

expect extend("abcde", 65) == "abcdeacbedccaedebcaecdebcaaccdebcdeaccdebbedeaccdeacbedeaccdceacbedeacc"
