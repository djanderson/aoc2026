import "input.txt" as input : Str

Cmd : U8

main! = |_| {
	expect part1("roygbv".iter_utf8()) == Ok(11)
	expect part1("vbgyor".iter_utf8()) == Ok(30)
	expect part1("vvvvvv".iter_utf8()) == Ok(35)

	distance1 = part1(input.trim().iter_utf8())?
	echo!("Part 1: ${distance1.to_str()}\n")

	expect part2("vrvbvg".iter_utf8()) == Ok(33)
	expect part2("groovyyoyo".iter_utf8()) == Ok(55)
	expect part2("roygbvroygbvroygbv".iter_utf8()) == Ok(103)

	distance2 = part2(input.trim().iter_utf8())?
	echo!("Part 2: ${distance2.to_str()}\n")

	Ok({})
}

## Given a program of waypoint instructions, calculate the total distance traveled.
part1 : Iter(Cmd) -> Try(U64, [InvalidCommand])
part1 = |program| {
	var $current_waypoint = 'r'
	var $distance_traveled = 0

	for next_waypoint in program {
		$distance_traveled = $distance_traveled + waypoint_distance($current_waypoint, next_waypoint)?
		$current_waypoint = next_waypoint
	}

	Ok($distance_traveled)
}

## Given a program of waypoint instructions, determine which ordering would produce the largest distance.
part2 : Iter(Cmd) -> Try(U64, [InvalidCommand])
part2 = |program| {
    var $current_waypoint = 'r'
	var $distance_traveled = 0

    var $counts = count_waypoints(program)

    while !$counts.is_empty() {
        var $next_waypoint = $current_waypoint
        var $farthest_distance = 0

        for waypoint in $counts.keys() {
            distance = waypoint_distance($current_waypoint, waypoint)?
            if distance > $farthest_distance {
                $farthest_distance = distance
                $next_waypoint = waypoint
            }
        }

        # SAFETY: next_waypoint is a key set in the above loop.
        count = $counts.get($next_waypoint) ?? crash "unreachable"
        $counts = $counts.remove($next_waypoint)

        # Travel to the next farthest waypoint and then 6 steps for each additional one of them.
        $distance_traveled = $distance_traveled + $farthest_distance + 6 * (count - 1)
        $current_waypoint = $next_waypoint
    }

    Ok($distance_traveled)
}

waypoint_distance : Cmd, Cmd -> Try(U64, [InvalidCommand])
waypoint_distance = |current, next| {
	current_pos = waypoint_position(current)?
	next_pos = waypoint_position(next)?

	if current_pos == next_pos {
		Ok(6)
	} else if current_pos > next_pos {
		Ok(6 - current_pos + next_pos)
	} else {
		Ok(next_pos - current_pos)
	}
}

waypoint_position : Cmd -> Try(U64, [InvalidCommand])
waypoint_position = |cmd| {
	match cmd {
		'r' => Ok(0)
		'o' => Ok(1)
		'y' => Ok(2)
		'g' => Ok(3)
		'b' => Ok(4)
		'v' => Ok(5)
		_ => Err(InvalidCommand)
	}
}

## Counts waypoints commands, but does not validate them.
count_waypoints : Iter(Cmd) -> Dict(Cmd, U64)
count_waypoints = |commands| {
    commands.fold(Dict.empty(), |counts, cmd| {
        count = counts.get(cmd) ?? 0.U64
        counts.insert(cmd, count + 1)
    })
}
