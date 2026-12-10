import "./input/t10" as t10 : Str

Day10 :: {}.{
	p1 : Str -> U64
	p1 = |input|
		create_regions(input)
			|> List.fold(
				1,
				|product, region| product * Set.fold(region.robots, 0, |sum, robot| sum + bfs_shelter(region, Set.single(robot), Dict.empty())),
			)

	expect Day10.p1(t10) == 48384

	p2 : Str -> I64
	p2 = |_input| 0

	expect Day10.p2(t10) == 0
}

Position : (U64, U64)

Tile := [Path, Crystal, Robot, Shelter].{
	is_eq : _
	to_hash : _

	to_str : Tile -> Str
	to_str = |tile| match tile {
		Crystal => "#"
		Path => "."
		Robot => "@"
		Shelter => "S"
	}
}

Region := { map : Dict(Position, Tile), robots : Set(Position), shelters : Set(Position), w : U64, h : U64 }.{
	create : Str -> Region
	create = |input| {
		lines = input |> Str.trim |> Str.split_on("\n")
		h = List.len(lines)
		w = (lines |> List.first ?? crash "w") |> Str.count_utf8_bytes
		map = lines
			|> List.fold_with_index(
				Dict.empty(),
				|acc, line, j| Str.to_utf8(line)
					|> List.fold_with_index(
						acc,
						|acc_, c, i| {
							acc_
								|> Dict.insert(
									(i, j),
									match c {
										'#' => Crystal
										'.' => Path
										'@' => Robot
										'S' => Shelter
										_ => crash "match ${Str.from_utf8_lossy([c])}"
									},
								)
						},
					),
			)
		(robots, shelters) = map
			|> Dict.fold(
				(Set.empty(), Set.empty()),
				|(rs, shs), k, v| match v {
					Shelter => (rs, Set.insert(shs, k))
					Robot => (Set.insert(rs, k), shs)
					_ => (rs, shs)
				},
			)
		{ map, w, h, robots, shelters }
	}

	at_position : Region, Position -> Tile
	at_position = |region, p| Dict.get(region.map, p) ?? crash "invalid position"

	to_str : Region -> Str
	to_str = |region| {
		var $str = ""
		for j in 0..<region.h {
			for i in 0..<region.w {
				$str = "${$str}${region.at_position((i, j)).to_str()}"
			}
			$str = "${$str}+\n"
		}
		$str
	}
}

split_input : Str -> List(Str)
split_input = |input| input |> Str.trim |> Str.split_on("\n\n")

create_regions : Str -> List(Region)
create_regions = |input| input |> split_input |> List.map(Region.create)

directions = [
	Up,
	Right,
	Down,
	Left,
]

adjacent_positions : Region, Position -> Set(Position)
adjacent_positions = |region, (x, y)| {
	directions
		|> List.keep_oks(
			|d| match d {
				Up => if (y == 0) Err(OutOfBound) else Ok((x, y - 1))
				Right => if (x == region.w - 1) Err(OutOfBound) else Ok((x + 1, y))
				Down => if (y == region.h - 1) Err(OutOfBound) else Ok((x, y + 1))
				Left => if (x == 0) Err(OutOfBound) else Ok((x - 1, y))
			},
		)
		|> List.keep_if(
			|p| {
				match region.at_position(p) {
					Path | Shelter => True
					_ => False
				}
			},
		)
		|> Set.from_list
}

bfs_shelter : Region, Set(Position), Dict(Position, Position) -> U64
bfs_shelter = |region, to_visit, parents| {
	reached_shelter = to_visit.intersection(region.shelters)
	if reached_shelter.len() > 0 {
		shelter = reached_shelter.to_list() |> List.first ?? crash "shelter"
		path_legth(region, parents, shelter, 0)
	} else {
		(next, parents_) = to_visit
			|> Set.fold(
				(Set.empty(), parents),
				|(next_, ps), p| {
					adj = adjacent_positions(region, p) |> Set.difference(Dict.keys(ps) |> Set.from_list)
					(next_.union(adj), Set.fold(adj, ps, |acc, p_| Dict.insert(acc, p_, p)))
				},
			)
		bfs_shelter(region, next, parents_)
	}
}

path_legth : Region, Dict(Position, Position), Position, U64 -> U64
path_legth = |region, parents, current, length| {
	parent = Dict.get(parents, current) ?? crash "path_legth"
	if region.at_position(parent) == Robot {
		length + 1
	} else {
		path_legth(region, parents, parent, length + 1)
	}
}
