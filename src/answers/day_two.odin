package answers

import "core:fmt"
import "core:os"
import "core:strings"
import "core:testing"

ROYGBV :: "roygbv"

solve_day_two :: proc(part: u8, content: string) -> (string, os.Error) {
	switch (part) {
	case 1:
		return solve_part_one(content)
	case 2:
		return solve_part_two(content)
	case:
		unreachable()
	}
}

@(private = "file")
solve_part_one :: proc(content: string) -> (result: string, err: os.Error) {
	roygbv := ROYGBV

	starting_position := 'r' // Otherwise known as 'r'
	distance_travelled: uintptr = 0
	starting_position_index: uintptr = 0

	for char in content {
		distance := calculate_distance(starting_position, char)

		distance_travelled += distance
		starting_position = rune(roygbv[distance_travelled % uintptr(len(roygbv))])
	}
	return fmt.aprintf("%d", distance_travelled), nil
}

@(private = "file")
solve_part_two :: proc(content: string) -> (result: string, err: os.Error) {
	roygbv := ROYGBV

	current_rune := 'r'
	occurence_map := get_char_occurences(content)
	defer delete(occurence_map)

	distance_travelled: u32 = 0

	builder := strings.builder_make_len_cap(0, len(content), context.temp_allocator)

	for i in 0 ..< len(content) {
		largest_distance, next_rune := find_largest_distance(current_rune, occurence_map)
		current_rune = next_rune
		distance_travelled += u32(largest_distance)

		strings.write_rune(&builder, current_rune)

		occurence_map[current_rune] -= 1
	}

	r := strings.to_string(builder)

	return fmt.aprintf("%d", distance_travelled), nil
}

@(private = "file")
find_largest_distance :: proc(
	from: rune,
	occurence_map: map[rune]u16,
) -> (
	distance: u8,
	to: rune,
) {
	max: u8 = 0
	destination_rune: rune

	for char in ROYGBV {
		distance := u8(calculate_distance(from, char))
		if (occurence_map[char] > 0) && distance > max {
			max = distance
			destination_rune = char
		}
	}

	return max, destination_rune
}

@(private = "file")
char_to_index :: proc(char: rune) -> int {
	return strings.index_rune(ROYGBV, char)
}

@(private = "file")
calculate_distance :: proc(from: rune, to: rune) -> uintptr {
	from_index := char_to_index(from)
	to_index := char_to_index(to)

	if from_index == to_index {
		return len(ROYGBV)
	}

	if from_index > to_index {
		return uintptr(len(ROYGBV) - (from_index - to_index))
	}

	return uintptr(to_index - from_index)
}

@(private = "file")
get_char_occurences :: proc(input: string) -> map[rune]u16 {
	occurence_map := make(map[rune]u16, len(input))
	for char in input {
		occurence_map[char] += 1
	}

	return occurence_map
}

@(test)
day_two_part_one_test :: proc(t: ^testing.T) {
	inputs := []string{"roygbv", "vbgyor", "vvvvvv"}
	expecteds := []string{"11", "30", "35"}

	length := len(inputs)

	for i in 0 ..< length {
		input := inputs[i]
		expected := expecteds[i]

		result, err := solve_day_two(1, input)
		defer delete(result)

		testing.expect(
			t,
			result == expected,
			fmt.tprintf("Expected: %s | Received: %s", expected, result),
		)

	}
}

@(test)
day_two_part_two_test :: proc(t: ^testing.T) {
	inputs := []string{"vrvbvg", "groovyyoyo", "roygbvroygbvroygbv"}
	expecteds := []string{"33", "55", "103"}

	length := len(inputs)

	for i in 0 ..< length {
		input := inputs[i]
		expected := expecteds[i]

		result, err := solve_day_two(2, input)
		defer delete(result)

		testing.expect(
			t,
			result == expected,
			fmt.tprintf("Expected: %s | Received: %s", expected, result),
		)

	}
}
