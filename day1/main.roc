import "input.txt" as input : Str

Id :: U64.{
    is_eq : _
    to_hash : _

    from_str : Str -> Try(Id, [BadNumStr])
    from_str = |s| U64.from_str(s).map_ok(|n| Id.(n))

    to_inspect = |Id.(n)| "Id(${n.to_str()})"
}

Count : U64

## Counts the occurences of each unique id.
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
	counts.to_list() |> List.sort_by(|(_, id_count)| id_count)
}

## Select 3 least frequent ids.
select_bottom_3_ids : List((Id, Count)) -> List(Id)
select_bottom_3_ids = |ids_by_frequency| {
    ids_by_frequency.map(|(id, _)| id).take_last(3)
}

## Select 3 most frequent ids.
select_top_3_ids : List((Id, Count)) -> List(Id)
select_top_3_ids = |ids_by_frequency| {
    ids_by_frequency.map(|(id, _)| id).take_first(3)
}

### Returns the product of the 3 most frequent ids.
part1: List(Id) -> U64
part1 = |ids| {
	top_3 = count_ids(ids) |> sort_ids_by_frequency |> select_bottom_3_ids
    top_3.fold(1.U64, |product, Id.(n)| product * n)
}

### Returns the product of the 3 least frequent ids.
part2: List(Id) -> U64
part2 = |ids| {
	top_3 = count_ids(ids) |> sort_ids_by_frequency |> select_top_3_ids
    top_3.fold(1.U64, |product, Id.(n)| product * n)
}

main! = |_| {
    ids = input.trim().split_on("\n") |> List.map_try(Id.from_str)?

    p1_answer = part1(ids)
    expect p1_answer == 39288496
    echo!("Part 1: ${part1(ids).to_str()}\n")

    p2_answer = part2(ids)
    expect p2_answer == 102181716
    echo!("Part 2: ${part2(ids).to_str()}\n")

	Ok({})
}
