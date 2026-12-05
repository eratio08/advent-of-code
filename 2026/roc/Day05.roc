Day05 :: {}.{
	p1 : Str -> U64
	p1 = |input| input |> count_numbers

	expect Day05.p1("[9] [*9] [/2] [1->9] [oct] [bksp]") == 4268

	p2 : Str -> U64
	p2 = |input| input
		|> parse_input
		|> possible_numbers(10_000)
		|> Set.iter
		|> Iter.sum

	expect Day05.p2("[9] [*9] [/2] [1->9] [oct] [bksp]") == 35332647
}

Button := [Num(U8), Mult(U8), Div(U8), Repl(U8, U8), Oct, Bksp].{
	is_eq : _

	parse : Str -> Try(Button, [BadNumStr])
	parse = |str| match str {
		"[*${n_str}]" => n_str |> U8.from_str |> Try.map_ok(|n| Mult(n))
		"[/${n_str}]" => n_str |> U8.from_str |> Try.map_ok(|n| Div(n))
		"[${n1_str}->${n2_str}]" => match (n1_str |> U8.from_str, n2_str |> U8.from_str) {
			(Ok(n1), Ok(n2)) => Ok(Repl(n1, n2))
			_ => Err(BadNumStr)
		}
		"[oct]" => Ok(Oct)
		"[bksp]" => Ok(Bksp)
		"[${n_str}]" => n_str |> U8.from_str |> Try.map_ok(|n| Num(n))
		_ => Err(BadNumStr)
	}

	expect parse("[9]") == Ok(Num(9))
	expect parse("[*9]") == Ok(Mult(9))
	expect parse("[/2]") == Ok(Div(2))
	expect parse("[1->9]") == Ok(Repl(1, 9))
	expect parse("[oct]") == Ok(Oct)
	expect parse("[bksp]") == Ok(Bksp)
}

Microwave := { digits : List(U8) }.{
	is_eq : _

	press : Microwave, Button -> Microwave
	press = |{ digits } as mw, btn| {
		new_mw = match btn {
			Num(n) => { digits: digits.append(n) }
			Mult(n) => (mw.value() * (U8.to_u64(n))) |> create
			Div(n) => (mw.value() / (U8.to_u64(n))) |> create
			Repl(n1, n2) => { digits: List.map(digits, |d| if (d == n1) n2 else d) }
			Oct => { digits: dect_to_oct(mw.value()) }
			Bksp => { digits: List.drop_last(digits, 1) }
		}
		if new_mw.valid_digits() {
			new_mw
		} else {
			mw
		}
	}

	expect press({ digits: [1, 0] }, Oct) == { digits: [1, 2] }

	value : Microwave -> U64
	value = |{ digits }| (
		digits
			|> List.map(|d| d + 48)
			|> Str.from_utf8 ?? crash "from utf8 failed"
	)
		|> U64.from_str ?? 0

	expect value({ digits: [1, 2, 3] }) == 123

	create : U64 -> Microwave
	create = |num| {
		num_str = U64.to_str(num)
		digits = Str.to_utf8(num_str) |> List.map(|d| d - 48)
		{ digits }
	}

	expect create(12) == { digits: [1, 2] }

	valid_digits : Microwave -> Bool
	valid_digits = |{ digits }| List.len(digits) <= 4
}

parse_input : Str -> List(Button)
parse_input = |str| str.trim().split_on(" ")
	|> List.map_try(Button.parse) ?? crash "failed to parse ${str}"

# naive solution
count_numbers : Str -> U64
count_numbers = |input| {
	buttons = input |> parse_input
	n_buttons = List.len(buttons)

	var $mw = Microwave.create(0)
	var $nums = Set.empty().insert(0)

	for b0_pos in 0..<n_buttons {
		for b1_pos in 0..<n_buttons {
			for b2_pos in 0..<n_buttons {
				b0 = List.get(buttons, b0_pos) ?? crash "b0"
				b1 = List.get(buttons, b1_pos) ?? crash "b1"
				b2 = List.get(buttons, b2_pos) ?? crash "b2"
				value = $mw.press(b0).press(b1).press(b2).value()

				$nums = Set.insert($nums, value)
				$mw = Microwave.create(0)
			}
		}
	}
	Set.fold($nums, 0, |acc, k| acc + k)
}

dect_to_oct : U64 -> List(U8)
dect_to_oct = |n| {
	var $num = n
	var $digits = []
	while $num != 0 {
		$digits = List.prepend($digits, U64.to_u8_wrap(($num % 8)))
		$num = $num / 8
	}

	$digits
}

expect (dect_to_oct(10) == [1, 2])

possible_numbers : List(Button), U64 -> Set(U64)
possible_numbers = |buttons, max_level| {
	bfs = |to_visit, visited, remaining_steps| {
		if (remaining_steps == 0 or to_visit.is_empty()) return visited

		neighbors = to_visit.to_list().join_map(
			|current| {
				buttons.map(|button| Microwave.create(current).press(button).value())
			},
		)

		next_to_visit = Set.from_list(neighbors).difference(visited)

		bfs(next_to_visit, visited.union(next_to_visit), remaining_steps - 1)
	}

	initial = Set.single(0)
	bfs(initial, initial, max_level)
}
