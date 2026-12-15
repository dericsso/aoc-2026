package answers

import "core:fmt"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"
import "core:testing"

@(private)
Entry :: struct {
	key:   string,
	count: u8,
}

@(private)
SortOrder :: enum {
	Ascending,
	Descending,
}


solve_day_one :: proc(part: u8, content: string) -> (string, os.Error) {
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
	sort_order := SortOrder.Descending
	entries := solve_problem(content, &sort_order) or_return
	defer delete(entries)

	top_three := entries[:3]
	res := calculate_answer(top_three)
	return fmt.aprintf("%d", res), nil
}

@(private = "file")
calculate_answer :: proc(entries: []Entry) -> u32 {
	result: u32 = 1
	for entry in entries {
		val := strconv.parse_uint(entry.key) or_continue
		result *= u32(val)
	}

	return result
}

@(private = "file")
solve_part_two :: proc(content: string) -> (result: string, err: os.Error) {
	sort_order := SortOrder.Ascending
	entries := solve_problem(content, &sort_order) or_return
	defer delete(entries)

	top_three := entries[:3]
	res := calculate_answer(top_three)
	return fmt.aprintf("%d", res), nil
}

@(private = "file")
solve_problem :: proc(
	content: string,
	sort_order: ^SortOrder,
) -> (
	result: []Entry,
	err: os.Error,
) {
	trimmed := strings.trim_space(content)
	lines := strings.split(trimmed, "\n") or_return
	defer delete(lines)

	entries := count_id_occurences(lines) or_return

	slice.sort_by_with_data(entries, sort_entry, sort_order)

	return entries, nil
}

@(private = "file")
sort_entry :: proc(a, b: Entry, data: rawptr) -> bool {
	order := (^SortOrder)(data)^
	return a.count < b.count if order == .Ascending else a.count > b.count
}

@(private = "file")
count_id_occurences :: proc(ids: []string) -> (result: []Entry, err: os.Error) {
	occurence_map := make(map[string]u8)
	defer delete(occurence_map)

	for id in ids {
		occurence_map[id] += 1
	}

	entries: [dynamic]Entry

	for key, value in occurence_map {
		entry := Entry {
			key   = key,
			count = value,
		}

		_ = append(&entries, entry) or_return
	}

	return entries[:], nil
}

@(test)
day_one_part_one_test :: proc(t: ^testing.T) {
	testing_map := make(map[string]string)

	inputs := []string {
		"""
    57
    57
    55
    57
    76
    78
    57
    45
    43
    78
    43
    76
    43
    78
    57
    45
    57
    76
    43
    43
    76
    """,
	}

	expected := []string{"186276"}

	result, err := solve_day_one(1, inputs[0])
	defer delete(result)
	testing.expect(
		t,
		result == expected[0],
		fmt.tprintf("Expected: %s | Received: %s", expected[0], result),
	)
}

@(test)
day_one_part_two_test :: proc(t: ^testing.T) {
	testing_map := make(map[string]string)

	inputs := []string {
		"""
    57
    57
    55
    57
    76
    78
    57
    45
    43
    78
    43
    76
    43
    78
    57
    45
    57
    76
    43
    43
    76
    """,
	}

	expected := []string{"193050"}

	result, err := solve_day_one(2, inputs[0])
	defer delete(result)
	testing.expect(
		t,
		result == expected[0],
		fmt.tprintf("Expected: %s | Received: %s", expected[0], result),
	)
}
