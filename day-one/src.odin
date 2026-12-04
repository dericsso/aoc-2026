package main

import "core:bufio"
import "core:fmt"
import "core:os"
import "core:sort"
import "core:strconv"
import "core:strings"

Error :: enum {
	Parse_Error,
}

Entry :: struct {
	key:   uint,
	count: uint,
}

main :: proc() {
	boards := make(map[uint]uint)
	defer delete(boards)

	result, err := process_file_input("input.txt", &boards)

	if err != nil {
		fmt.println(err)
	}

	fmt.printfln("Result is: %d", result)
}

process_file_input :: proc(
	filepath: string,
	boards: ^map[uint]uint,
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


	// Loop through each line, and process it
	for {
		line := bufio.reader_read_slice(&r, '\n') or_break
		text := strings.trim_space(transmute(string)line)
		if err := process(text, boards); err != nil {
			fmt.eprintfln("Error parsing, not a valid base 10 number %s", text)
		}
	}

	// Turn the map into a list
	entries := make([]Entry, len(boards))
	defer delete(entries)

	i := 0
	for k, v in boards {
		entries[i] = Entry {
			key   = k,
			count = v,
		}
		i += 1
	}

	// Sort the entry by its count, we eventually only wants to take the 3 highest
	// Keeping it simple, we use linear sort
	sort.quick_sort_proc(entries[:], sort_entries)
	result: u128 = 1

	// Get the last 3 element
	for entry in entries[len(entries) - 3:] {
		result *= u128(entry.key)
	}

	return result, nil
}

process :: proc(num_string: string, boards: ^map[uint]uint) -> Error {
	num, ok := strconv.parse_int(num_string)
	if !ok {
		return .Parse_Error
	}
	unum := transmute(uint)num

	boards[unum] += 1
	return nil
}

// Sort descendingly
sort_entries :: proc(a: Entry, b: Entry) -> int {
	result := 0
	if a.count < b.count {
		result = 1
	} else if a.count > b.count {
		result = -1
	}
	return result
}
