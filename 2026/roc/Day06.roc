import "./input/t06" as t06 : Str
import Lib

Day06 :: {}.{
	# Idea: find corners then bfs, the node last in the list is the center,
	# as going inwards the last node reached will be the center
	p1 : Str -> U16
	p1 = |input| {
		g = input |> Grid.create
		c = g.to_connected()
		corners = Dict.keep_if(c.adj, |(_k, v)| Set.len(v) == 2) |> Dict.keys |> Set.from_list
		bfs(c, corners, corners)
	}

	expect Day06.p1(t06) == 6

	# Idea: use adjacent corners to anchor the coordination system,
	p2 : Str, Dict(U16, (U16, U16)), U16 -> (U16, U16)
	p2 = |input, anchor_ligths, target| {
		g = Grid.create(input).to_connected()
		(corner_1, corner_2, side_len) = find_adjacent_corners(g)

		anchor_pairs =
			Dict.to_list(anchor_ligths)
				|> List.map(|(k, target_pos)| (local_coords(g, corner_1, corner_2, side_len, k), target_pos))

		(l1, (x1, y1)) = List.first(anchor_pairs) ?? crash "No anchors provided"
		rota = rotate_and_flipp(anchor_pairs, side_len)

		(ox1, oy1) = orient(l1, side_len, rota)
		(ox_target, oy_target) = local_coords(g, corner_1, corner_2, side_len, target) |> orient(side_len, rota)

		(x1 + ox_target - ox1, y1 + oy_target - oy1)
	}

	# expect Day06.p2(t06, Dict.from_list([(1, (11, 20)), (2, (10, 22)), (3, (12, 20))]), 7) == (12, 22)
}

Grid :: { adj : Dict(U16, Set(U16)) }.{
	to_inspect : Grid -> Str
	to_inspect = |{ adj }| Dict.to_inspect(adj)

	create : Str -> Grid
	create = |str| str
		|> Str.trim
		|> Str.split_on("\n")
		|> List.map(parse_line)
		|> Dict.from_list
		|> (|adj| { adj: adj })

	from_adj : Dict(U16, Set(U16)) -> Grid
	from_adj = |adj| { adj: adj }

	to_connected : Grid -> Grid
	to_connected = |g| {
		adj = g.adj
		insert_edge = |acc, from, to| Dict.update(
			acc,
			from,
			|e| match e {
				Err(_) => Ok(Set.single(to))
				Ok(vs) => Ok(Set.insert(vs, to))
			},
		)

		Dict.fold(
			adj,
			Dict.empty(),
			|acc, k, vs| {
				Set.fold(vs, acc, |acc_, v_| acc_ |> insert_edge(k, v_) |> insert_edge(v_, k))
			},
		)
	}
		|> from_adj
}

parse_line : Str -> (U16, Set(U16))
parse_line = |str| match str {
	"${id_str}-${ids_str}" => {
		id = to_u16(id_str)
		ids = Str.split_on(ids_str, ",") |> List.map(to_u16) |> Set.from_list
		(id, ids)
	}
	_ => crash "failed on ${str}"
}

to_u16 : Str -> U16
to_u16 = |str| U16.from_str(str) ?? crash "Failed to parse ${str}"

bfs : Grid, Set(U16), Set(U16) -> U16
bfs = |g, to_visit, visited| {
	match Set.len(to_visit) {
		1 => Set.to_list(to_visit).first() ?? crash "bfs"
		_ => {
			next = to_visit |> Set.join_map(|n| Dict.get(g.adj, n) ?? Set.empty())
			to_visit_ = Set.difference(next, visited)
			visited_ = Set.union(visited, to_visit_)
			bfs(g, to_visit_, visited_)
		}
	}
}

bfs_find : Grid, Set(U16), Set(U16), U16, U16 -> U16
bfs_find = |g, to_visit, visited, target, distance| {
	if to_visit.is_empty() or to_visit.contains(target) {
		distance
	} else {
		next = to_visit |> Set.join_map(|n| Dict.get(g.adj, n) ?? Set.empty())
		to_visit_ = Set.difference(next, visited)
		visited_ = Set.union(visited, to_visit_)
		bfs_find(g, to_visit_, visited_, target, distance + 1)
	}
}

expect {
	g = Grid.create("1-2,3\n2-4\n3-4\n4-5").to_connected()
	start = Set.single(1)
	d = bfs_find(g, start, start, 5, 0)
	d == 3
}

expect {
	g = Grid.create("1-2,3\n2-4\n3-4\n4-5").to_connected()
	d3 = bfs_find(g, Set.single(1), Set.single(1), 5, 0)
	d0 = bfs_find(g, Set.single(1), Set.single(1), 1, 0)
	d3 == 3 and d0 == 0
}

find_adjacent_corners : Grid -> (U16, U16, U16)
find_adjacent_corners = |g| {
	corners =
		Dict.to_list(g.adj)
			|> List.keep_if(|(_id, nbrs)| Set.len(nbrs) == 2)
			|> List.map(|(id, _nbrs)| id)

	c0 = List.first(corners) ?? crash "No corners found"
	corner_dists =
		List.drop_first(corners, 1)
			|> List.map(|c| (c, bfs_find(g, Set.single(c0), Set.single(c0), c, 0)))

	(c1, m) =
		List.fold(
			corner_dists,
			List.first(corner_dists) ?? crash "Not enough corners",
			|(best_c, best_d), (c, d)| if d < best_d {
				(c, d)
			} else {
				(best_c, best_d)
			},
		)

	(c0, c1, m)
}

# coords of light relative to the corners
local_coords : Grid, U16, U16, U16, U16 -> (U16, U16)
local_coords = |g, corner_1, corner_2, side_len, light| {
	d0 = bfs_find(g, Set.single(corner_1), Set.single(corner_1), light, 0)
	d1 = bfs_find(g, Set.single(corner_2), Set.single(corner_2), light, 0)
	row = (d0 - d1 + side_len) // 2
	column = (d0 + d1 - side_len) // 2
	(row, column)
}

Orientation : [Id, FlipH, FlipV, Rot180, FlipDiag, Rot90, Rot270, FlipAntiDiag]

orientations : List(Orientation)
orientations = [Id, FlipH, FlipV, Rot180, FlipDiag, Rot90, Rot270, FlipAntiDiag]

orient : (U16, U16), U16, Orientation -> (U16, U16)
orient = |(r, c), m, o| match o {
	Id => (r, c)
	FlipH => (r, m - c)
	FlipV => (m - r, c)
	Rot180 => (m - r, m - c)
	FlipDiag => (c, r)
	Rot90 => (c, m - r)
	Rot270 => (m - c, r)
	FlipAntiDiag => (m - c, m - r)
}

rotate_and_flipp : List(((U16, U16), (U16, U16))), U16 -> Orientation
rotate_and_flipp = |anchor_pairs, side_len| {
	(l1, (x1, y1)) = List.first(anchor_pairs) ?? crash "No anchors provided"

	orientations
		|> List.keep_if(
			|rota| {
				(ox1, oy1) = orient(l1, side_len, rota)
				List.all(
					anchor_pairs,
					|(local, (tx, ty))| {
						(ox, oy) = orient(local, side_len, rota)
						(ox + x1 == tx + ox1) and (oy + y1 == ty + oy1)
					},
				)
			},
		)
		|> List.first
		?? crash "No matching orientation found"
}
