package main

import "answers"
import "core:fmt"
import "core:os"
import "core:strconv"

FILE_CONTENTS := []string {
	"inputs/day_one.txt",
	"inputs/day_two.txt",
	"inputs/day_three.txt",
	"inputs/day_four.txt",
	"inputs/day_five.txt",
}

Solver :: proc(part: u8, content: string) -> (string, os.Error)

main :: proc() {
	day, part, err := get_arguments()
	if err != nil {
		fmt.eprintfln("Something happened: %s", err)
		return
	}

	day_index := day - 1
	file_path := FILE_CONTENTS[day_index]

	file_content, read_err := read_file(file_path)
	defer delete(file_content)
	if read_err != nil {
		fmt.eprintfln("Error reading file due to: %s", err)
	}

	solvers := []Solver {
		answers.solve_day_one,
		answers.solve_day_two,
		answers.solve_day_three,
		answers.solve_day_four,
		answers.solve_day_five,
	}

	result, solve_err := solvers[day_index](part, file_content)
	defer delete(result)
	if solve_err != nil {
		fmt.eprintfln("An error happened while solving: %s", solve_err)
		return
	}
	fmt.println(result)
}

read_file :: proc(filepath: string) -> (result: string, err: os.Error) {
	data := os.read_entire_file_from_path(filepath, context.allocator) or_return
	return transmute(string)data, nil
}

get_arguments :: proc() -> (day: u8, part: u8, err: os.Error) {
	args := os.args
	if len(args) != 3 {
		return 0, 0, os.General_Error.Invalid_Command
	}

	day_num, day_ok := strconv.parse_uint(args[1], 10)
	if !day_ok || day_num < 1 || day_num > 12 {
		return 0, 0, os.General_Error.Invalid_Command
	}

	part_num, part_ok := strconv.parse_uint(args[2], 10)
	if !part_ok || part_num < 1 || part_num > 2 {
		return 0, 0, os.General_Error.Invalid_Command
	}

	return u8(day_num), u8(part_num), nil
}
