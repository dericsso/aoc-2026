// TODO: Solve Day three part two
package answers

import "core:fmt"
import "core:os"
import "core:strings"
import "core:testing"

Vec2 :: [2]i16
Tree_Set :: map[Vec2]struct{}

solve_day_three :: proc(part: u8, content: string) -> (string, os.Error) {
	trimmed := strings.trim_space(content)
	switch (part) {
	case 1:
		return solve_part_one(trimmed)
	case 2:
		return solve_part_two(trimmed)
	case:
		unreachable()
	}
}


@(private = "file")
solve_part_one :: proc(content: string) -> (result: string, err: os.Error) {
	tree_positions := get_tree_positions(content)
	defer delete(tree_positions)

	square_founded_count: u16 = 0

	// 1. Strategy is to first determine the top left
	// 2. Then find the top right candidates
	// 3. For each top right candidates, determine their length, and check if tree existed at top left + length, and top right + length positions
	// 4. If it does then count that as a square and try other candidates
	for tree_position in tree_positions {
		// Find a matching top right candidates
		top_right_candidates := find_top_right_candidates(tree_position, tree_positions)
		defer delete(top_right_candidates)

		square_founded := find_square_from_top_left(
			tree_position,
			top_right_candidates,
			tree_positions,
		)

		square_founded_count += square_founded
	}

	return fmt.aprintf("%d", square_founded_count), nil
}

@(private = "file")
find_top_right_candidates :: proc(for_pos: Vec2, tree_positions: Tree_Set) -> []Vec2 {
	candidates: [dynamic]Vec2

	for tree_position in tree_positions {
		if tree_position.x > for_pos.x && tree_position.y == for_pos.y {
			append(&candidates, tree_position)
		}
	}

	return candidates[:]
}

@(private = "file")
find_square_from_top_left :: proc(
	top_left: Vec2,
	top_right_candidates: []Vec2,
	tree_positions: Tree_Set,
) -> (
	square_founded: u16,
) {
	for candidate in top_right_candidates {
		side_length := (candidate - top_left).x

		bottom_left_pos := top_left + Vec2{0, side_length}
		if bottom_left_pos not_in tree_positions {
			continue
		}

		bottom_right_pos := candidate + Vec2{0, side_length}
		if bottom_right_pos not_in tree_positions {
			continue
		}

		// Ensure that bottom right aligned with bottom left (same y)
		if bottom_right_pos.y != bottom_left_pos.y {
			continue
		}

		square_founded += 1
	}

	return
}

@(private = "file")
solve_part_two :: proc(content: string) -> (result: string, err: os.Error) {
	return "", nil
}

// It return a map so it can be a set, so read are O(1)
get_tree_positions :: proc(input: string) -> Tree_Set {
	set := make(map[Vec2]struct{})

	rows := strings.split(input, "\n", context.temp_allocator)

	for row, y in rows {
		for char, x in row {
			if char == '#' {
				set[Vec2{i16(x), i16(y)}] = {}
			}
		}
	}

	return set
}

@(test)
day_three_part_one_test :: proc(t: ^testing.T) {
	inputs := []string {
		"""
  #...#
  .....
  .....
  .....
  #...#
  """,
		"""
  .#..#
  .....
  .....
  .#..#
  .....
  """,
		"""
  .....
  .....
  .##..
  .##..
  .....
  """,
		"""
  #.###
  .##.#
  ##.##
  .#.#.
  .##.#
  """,
		"""
  #..#
  .##.
  .##.
  #..#
  """,
		"""
  #...#
  .....
  ..#.#
  .....
  #.#.#
  """,
		"""
  #...#..
  .......
  ..#...#
  .......
  #...#..
  .......
  ..#...#
  """,
		"""
  .##..
  .##.#
  .....
  #.##.
  ..##.
  """,
		"""
  #.#.#
  .....
  #.#.#
  .....
  #.#.#
  """,
		"""
  #####
  #####
  #####
  #####
  #####
  """,
	}
	expecteds := []string{"1", "1", "1", "1", "2", "2", "2", "2", "5", "30"}

	length := len(inputs)

	for i in 0 ..< length {
		input := inputs[i]
		expected := expecteds[i]

		result, err := solve_day_three(1, input)
		defer delete(result)

		testing.expect(
			t,
			result == expected,
			fmt.tprintf("Expected: %s | Received: %s", expected, result),
		)

	}
}
