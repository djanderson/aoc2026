import "input.txt" as input : Str

Id :: U64.{
	is_eq : _
	to_hash : _

	from_str : Str -> Try(Id, [BadNumStr])
	from_str = |s| U64.from_str(s).map_ok(|n| Id.(n))

	to_inspect = |Id.(n)| "Id(${n.to_str()})"
}

Count : U64

main! = |_| {
	ids = input.trim().split_on("\n").map_try(Id.from_str)?

	p1_answer = part1(ids)
	expect p1_answer == 39288496
	echo!("Part 1: ${part1(ids).to_str()}\n")

	p2_answer = part2(ids)
	expect p2_answer == 102181716
	echo!("Part 2: ${part2(ids).to_str()}\n")

	Ok({})
}

## Return the product of the 3 most frequent ids.
part1 : List(Id) -> U64
part1 = |ids| {
	most_frequent_3 = count_ids(ids) |> sort_ids_by_frequency |> select_3_most_frequent_ids
	most_frequent_3.fold(1.U64, |product, Id.(n)| product * n)
}

## Return the product of the 3 least frequent ids.
part2 : List(Id) -> U64
part2 = |ids| {
	least_frequent_3 = count_ids(ids) |> sort_ids_by_frequency |> select_3_least_frequent_ids
	least_frequent_3.fold(1.U64, |product, Id.(n)| product * n)
}

select_3_most_frequent_ids : List((Id, Count)) -> List(Id)
select_3_most_frequent_ids = |ids_by_frequency| {
	ids_by_frequency.map(|(id, _)| id).take_last(3)
}

select_3_least_frequent_ids : List((Id, Count)) -> List(Id)
select_3_least_frequent_ids = |ids_by_frequency| {
	ids_by_frequency.map(|(id, _)| id).take_first(3)
}

## Count the occurences of each unique id.
count_ids : List(Id) -> Dict(Id, Count)
count_ids = |ids| ids.fold(
	Dict.empty(),
	|counts, id| {
		id_count = counts.get(id) ?? 0
		counts.insert(id, id_count + 1)
	},
)

## Sort ids from least frequent to most frequent.
sort_ids_by_frequency : Dict(Id, Count) -> List((Id, Count))
sort_ids_by_frequency = |counts| {
	counts.to_list().sort_by(|(_, id_count)| id_count)
}
