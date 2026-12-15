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

	trimmed := strings.trim_space(content)
	starting_position := 'r' // Otherwise known as 'r'
	distance_travelled: uintptr = 0
	starting_position_index: uintptr = 0

	for char in trimmed {
		distance := calculate_distance(starting_position, char)

		distance_travelled += distance
		starting_position = rune(roygbv[distance_travelled % uintptr(len(roygbv))])
	}
	return fmt.aprintf("%d", distance_travelled), nil
}

@(private = "file")
solve_part_two :: proc(content: string) -> (result: string, err: os.Error) {
	return "", nil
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
