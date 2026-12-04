import "./input/t04" as t04 : Str

Day04 :: {}.{
	p1 : Str -> U64
	p1 = |input| input |> get_lines |> List.fold(0, |acc, line| count_colors(line) + acc)

	expect Day04.p1(t04) == 16

	p2 : Str -> U64
	p2 = |input| input |> Str.replace_each("\n", "") |> count_colors

	expect Day04.p2("rro???g?g?????r???????g???yy?v?o???vb?g???y??v?or????r?o????????r??v?r") == 16
}

Color := [Red, Orange, Yellow, Green, Blue, Violet, Illegible].{
	is_eq : _
	to_hash : _

	from : U8 -> Color
	from = |ch| match ch {
		'r' => Red
		'o' => Orange
		'y' => Yellow
		'g' => Green
		'b' => Blue
		'v' => Violet
		_ => Illegible
	}
}

Code : List(Color)

get_lines : Str -> List(Str)
get_lines = |input| input
	|> Str.trim
	|> Str.split_on("\n")

to_code : Str -> Code
to_code = |line| line.to_utf8().map(Color.from)

count_used_colors : Code -> U64
count_used_colors = |ls| Set.from_list(ls.keep_if(|v| v != Illegible)) |> Set.len

count_colors : Str -> U64
count_colors = |line| {
	code = to_code(line)
	used_colors = count_used_colors(code)

	if used_colors <= 1 {
		1
	} else {
		for len in (used_colors.max(1))..=code.len() {
			if prints(code, len) {
				return len
			}
		}
		used_colors
	}
}

expect count_colors("o??v???y") == 5 # ovyvo -> ovyvoovy
expect count_colors("??bg?v??") == 4 # bvbg -> bvbgbvbg
expect count_colors("??b?????") == 1
expect count_colors("???") == 1
expect count_colors("v?g") == 3

prints : List(Color), U64 -> Bool
prints = |code, len| {
	result_dict = code.fold_with_index_until(
		Dict.empty(),
		|dict, color, i|
			match color {
				Illegible => Continue(dict)
				color_ => match dict.get(i % len) {
					Err(_) => Continue(dict.insert(i % len, color_))
					# try to fill the rest of the code into the len-sized window
					# if it fits repeated until then end it is the matching combination
					Ok(c) => if (c == color_) Continue(dict) else Break(Dict.empty())
				}
			},
	)

	!result_dict.is_empty()
}
