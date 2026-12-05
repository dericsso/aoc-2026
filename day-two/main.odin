package main

import "core:bufio"
import "core:fmt"
import "core:math"
import "core:os"
import "core:strings"

ROYGBV := "roygbv"

Error :: enum {
	File_Error,
}

main :: proc() {
	rune_map := make(map[rune]uint)
	rune_map['r'] = 0
	rune_map['o'] = 1
	rune_map['y'] = 2
	rune_map['g'] = 3
	rune_map['b'] = 4
	rune_map['v'] = 5

	result, err := process_file_input("./input.txt", rune_map)
}

process_file_input :: proc(
	filepath: string,
	rune_map: map[rune]uint,
) -> (
	data: u128,
	err: os.Error,
) {
	current_dir := os.get_executable_directory(context.allocator) or_return
	f := os.open(filepath) or_return
	defer os.close(f)

	r: bufio.Reader
	buffer: [1024]byte

	bufio.reader_init_with_buf(&r, os.to_stream(f), buffer[:])
	defer bufio.reader_destroy(&r)

	for {
		line := bufio.reader_read_slice(&r, '\n') or_break
		text := strings.trim_space(transmute(string)line)
		parse_input(text, rune_map)
	}

	return 0, nil
}

parse_input :: proc(instructions: string, board_map: map[rune]uint) {
	length := len(instructions)

	distance_traveled: uint = 0

	// The robot's current position in the roygbv sequence
	position_index: uint = 0
	for instruction in instructions {
		fmt.println("=======")
		fmt.printfln("%r -> %r", ROYGBV[position_index], instruction)
		distance_between := calculate_distance_from_current(position_index, instruction, board_map)
		position_index = (position_index + distance_between) % 6
		distance_traveled += distance_between
	}

	fmt.println(distance_traveled)
}

calculate_distance_from_current :: proc(
	current: uint,
	instruction_rune: rune,
	board_map: map[rune]uint,
) -> uint {
	instruction_position := board_map[instruction_rune]

	// Its around the world!
	// If we are currently at 'r' and the instruction tell us to go to the next 'r' it takes 6 step
	if current == instruction_position {
		return 6
	}

	// If its greater, like if we're at v and the instruction say 'b', it will take 5 steps to go from v to another b
	if current > instruction_position {
		return 6 - (current - instruction_position)
	}

	return math.abs(instruction_position - current)
}
