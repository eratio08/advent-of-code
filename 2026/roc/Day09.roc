import "./input/t09_0" as t09_0 : Str
import "./input/t09_1" as t09_1 : Str
import "./input/t09_2" as t09_2 : Str

Day09 :: {}.{
	p1 : Str -> U64
	p1 = |input| Board.create(input).deduct().print_time()

	# expect Day09.p1(t09_0) == 26338
	expect Day09.p1(t09_1) == 50104
	expect Day09.p1(t09_2) == 1853455

	p2 : Str -> I64
	p2 = |_input| 0

	expect Day09.p2(t09_0) == 0
}

Position : (U64, U64)

BoardTile : (Position, Tile)

Board := { tiles : Dict(Position, Tile), cols : U64, rows : U64 }.{
	is_eq : _

	create : Str -> Board
	create = |input| {
		lines = input |> Str.trim |> Str.split_on("\n")
		rows = List.len(lines)
		cols = (List.first(lines) ?? "") |> Str.count_utf8_bytes
		tiles = lines
			|> List.fold_with_index(
				Dict.empty(),
				|acc, line, j| line |> Str.to_utf8
					|> List.fold_with_index(acc, |acc_, tile_str, i|
						acc_ |> Dict.insert((i, j), Tile.create(tile_str))),
			)
		{ tiles, cols, rows }
	}
	expect Board.create(t09_1) == {
		tiles: Dict.from_list([
			((0, 0), BelowRight),
			((1, 0), Horizontal),
			((2, 0), BelowLeft),
			((0, 1), Vertical),
			((1, 1), Obstruction),
			((2, 1), Vertical),
			((0, 2), AboveRight),
			((1, 2), Horizontal),
			((2, 2), AboveLeft),
		]),
		cols: 3,
		rows: 3,
	}

	tile_at : Board, Position -> Tile
	tile_at = |board, p| Dict.get(board.tiles, p) ?? crash "invalid tile"

	determine_tile_at : Board, Position -> Board
	determine_tile_at = |board, p| {
		match board.tile_at(p) {
			Damaged as t => {
				connections = directions
					|> List.fold(
						[],
						|acc, d| {
							match position_in_direction(board, p, d) {
								Ok(p_next) => List.prepend(acc, board.tile_at(p_next).connects_from(d))
								Err(_) => List.prepend(acc, Cannot)
							}
						},
					)
					|> List.rev
				tile = match connections {
					[Must, _, Must, _] | [_, Cannot, _, Cannot] => Vertical
					[_, Must, _, Must] | [Cannot, _, Cannot, _] => Horizontal
					[Must, Must, _, _] | [_, _, Cannot, Cannot] => AboveRight
					[Must, _, _, Must] | [_, Cannot, Cannot, _] => AboveLeft
					[_, Must, Must, _] | [Cannot, _, _, Cannot] => BelowRight
					[_, _, Must, Must] | [Cannot, Cannot, _, _] => BelowLeft

					_ => t
				}

				if t == tile {
					board
				} else {
					{ ..board, tiles: Dict.insert(board.tiles, p, tile) }
				}
			}
			_ => board
		}
	}

	deduct : Board -> Board
	deduct = |board| {
		new_board = board.tiles |> Dict.keys |> List.fold(board, |b, p| b.determine_tile_at(p))

		if board.tiles == new_board.tiles {
			new_board
		} else {
			deduct(new_board)
		}
	}

	print_time : Board -> U64
	print_time = |board| board.tiles
		|> Dict.fold(
			0,
			|acc, (x, y), v| {
				(v.print_time() * (1 + y + (x * 1000))) + acc
			},
		)

	to_str : Board -> Str
	to_str = |board| {
		var $str = ""
		for j in 0..<board.rows {
			for i in 0..<board.cols {
				$str = "${$str}${board.tile_at((i, j)).to_str()}"
			}
			$str = "${$str}\n"
		}
		$str
	}
}

Direction := [Above, Right, Below, Left]

directions = [
	Above,
	Right,
	Below,
	Left,
]

position_in_direction : Board, Position, Direction -> Try(Position, [OutOfBounds])
position_in_direction = |b, (x, y), d| {
	match d {
		Above => if (y == 0) Err(OutOfBounds) else Ok((x, y - 1))
		Right => if (x == b.cols - 1) Err(OutOfBounds) else Ok((x + 1, y))
		Below => if (y == b.rows - 1) Err(OutOfBounds) else Ok((x, y + 1))
		Left => if (x == 0) Err(OutOfBounds) else Ok((x - 1, y))
	}
}

# # is an obstruction; no traces can pass through this tile.
# . is a damaged trace. A trace clearly was supposed to be here, but you can't tell what shape it needs to be.
# | is a vertical trace. It connects to the tiles above and below it.
# - is a horizontal trace. It connects to its left and right.
# The last four types of tiles are all corner-shaped traces:
#     F connects to the tile below it and the tile to the right.
#     7 connects to the tile below it and the tile to the left.
#     L connects to the tile above it and the tile to the right.
#     J connects to the tile above it and the tile to the left.
Tile := [Obstruction, Damaged, Vertical, Horizontal, BelowRight, BelowLeft, AboveRight, AboveLeft].{
	is_eq : _

	create : U8 -> Tile
	create = |c| match c {
		'#' => Obstruction
		'.' => Damaged
		'|' => Vertical
		'-' => Horizontal
		'F' => BelowRight
		'7' => BelowLeft
		'L' => AboveRight
		'J' => AboveLeft
		_ => crash "can't create tile from this"
	}

	to_str : Tile -> Str
	to_str = |tile| match tile {
		Obstruction => "#"
		Damaged => "."
		Vertical => "|"
		Horizontal => "-"
		BelowRight => "F"
		BelowLeft => "7"
		AboveRight => "L"
		AboveLeft => "J"
	}

	# | takes 2 microseconds to print.
	# - takes 3 microseconds to print.
	# F takes 5 microseconds to print.
	# 7 takes 7 microseconds to print.
	# L takes 11 microseconds to print.
	# J takes 13 microseconds to print.
	print_time : Tile -> U64
	print_time = |tile| match tile {
		Vertical => 2
		Horizontal => 3
		BelowRight => 5
		BelowLeft => 7
		AboveRight => 11
		AboveLeft => 13
		# are not printed
		Obstruction => 0
		Damaged => 0
	}

	# From the view of another tile
	connects_from : Tile, Direction -> [Must, Cannot, Unknown]
	connects_from = |t, d| match (t, d) {
		(Vertical, Above) => Must
		(Vertical, Below) => Must
		(Horizontal, Left) => Must
		(Horizontal, Right) => Must
		(BelowLeft, Right) => Must
		(BelowLeft, Above) => Must
		(BelowRight, Left) => Must
		(BelowRight, Above) => Must
		(AboveLeft, Right) => Must
		(AboveLeft, Below) => Must
		(AboveRight, Left) => Must
		(AboveRight, Below) => Must
		(Damaged, _) => Unknown
		_ => Cannot
	}
}
