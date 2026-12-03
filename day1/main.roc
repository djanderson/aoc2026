import "input.txt" as input : Str

## Counts the occurences of each unique id.
count_ids : List(Str) -> Dict(Str, U64)
count_ids = |ids| ids.fold(
	Dict.empty(),
	|counts, id| {
		id_count = counts.get(id) ?? 0
		counts.insert(id, id_count + 1)
	},
)

part1 = || {
	counts = input.split_on("\n") |> count_ids |> Dict.to_list

	select_count = |(_, id_count)| id_count
	select_id = |(id, _)| id

	top_3_most_common_ids = counts.sort_by(select_count) |> List.map(select_id) |> List.take_last(3)

	top_3_most_common_ids.fold(
		1,
		|product, id| {
			parsed = match U64.from_str(id) {
				Ok(n) => n
				Err(_) => crash "Invalid id `${id}` is not a number"
			}
			product * parsed
		},
	)
}

main! = |_| {
	echo!("Part 1: ${Str.inspect(part1())}\n")
	Ok({})
}
