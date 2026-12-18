package answers

import "core:fmt"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"
import "core:testing"

Button_Parsing_Error :: enum {
	No_Bracket_Founded,
	Not_A_Number,
}

Day_Five_Error :: union {
	os.Error,
	Button_Parsing_Error,
}

Start_Type :: struct {
	value: int,
}

Multiply_Type :: struct {
	factor: int,
}

Division_Type :: struct {
	divisor: int,
}

Swap_Type :: struct {
	from: int,
	to:   int,
}

Bksp_Type :: struct {}
Oct_Type :: struct {}

Button_Type :: union {
	Start_Type,
	Multiply_Type,
	Division_Type,
	Swap_Type,
	Bksp_Type,
	Oct_Type,
}

Button :: struct {
	type: Button_Type,
}

solve_day_five :: proc(part: u8, content: string) -> (string, os.Error) {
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
	defer free_all(context.temp_allocator)

	inputs := strings.split(content, " ")
	buttons := parse_inputs(inputs)
	defer delete(buttons)

	delete(inputs)

	seen := make(map[int]struct{})
	defer delete(seen)
	explore(buttons[:], 0, 0, &seen)

	total := 0
	for k in seen {
		total += k
	}
	return fmt.aprint(total), nil
}

@(private = "file")
explore :: proc(buttons: []Button, value: int, depth: int, seen: ^map[int]struct{}) {
	seen[value] = {} // records depth 0, 1, 2 and 3, so "at most 3" is covered
	if depth == 3 {
		return
	}
	for b in buttons {
		n := value
		execute(&n, b.type)
		explore(buttons, n, depth + 1, seen)
	}
}

@(private = "file")
get_permutations :: proc(buttons: []Button, k: uintptr) -> [][]Button {
	result: [dynamic][]Button
	used := make([]bool, len(buttons))
	current := make([dynamic]Button, 0, k)
	defer delete(used)
	defer delete(current)

	do_permutation(buttons, k, used, &current, &result)

	return result[:]
}

do_permutation :: proc(
	buttons: []Button,
	k: uintptr,
	used: []bool,
	current: ^[dynamic]Button,
	result: ^[dynamic][]Button,
) {
	if uintptr(len(current^)) == k {
		append(result, slice.clone(current^[:]))
		return
	}

	for i in 0 ..< len(buttons) {
		if used[i] {
			continue
		}

		used[i] = true
		append(current, buttons[i])
		do_permutation(buttons, k, used, current, result)
		pop(current)
		used[i] = false
	}
}

@(private = "file")
execute :: proc(starting_value: ^int, type: Button_Type) {
	switch button in type {
	case Start_Type:
		starting_value^ = append_number(starting_value^, button.value)
	case Multiply_Type:
		starting_value^ *= button.factor
	case Division_Type:
		starting_value^ /= button.divisor
	case Bksp_Type:
		// Remove the rightmost digit
		starting_value^ = starting_value^ / 10
	case Oct_Type:
		starting_value^ = dec_to_oct(starting_value^)
	case Swap_Type:
		starting_value^ = swap_digit(starting_value^, button.from, button.to)
	}
}

@(private = "file")
append_number :: proc(current: int, value: int) -> int {
	if current == 0 {
		return value
	}

	scale := 10
	// Get the scale (the 10, 100, 1000, etc)
	for v := value / 10; v != 0; v /= 10 {
		scale *= 10
	}

	return current * scale + value
}

@(private = "file")
dec_to_oct :: proc(input: int) -> int {
	input := input
	result, place := 0, 1

	for input != 0 {
		result += (input % 8) * place
		input /= 8
		place *= 10
	}
	return result
}

@(private = "file")
swap_digit :: proc(input: int, needle: int, with: int) -> int {
	replaced, _ := strings.replace_all(
		fmt.tprint(input),
		fmt.tprint(needle),
		fmt.tprint(with),
		context.temp_allocator,
	)

	// We can guarantee that our string is an int
	converted, _ := strconv.parse_int(replaced)
	return converted
}

@(private = "file")
parse_inputs :: proc(inputs: []string) -> []Button {
	buttons := make([dynamic]Button, 0, len(inputs))
	for input in inputs {
		button := input_to_button(input) or_continue
		append(&buttons, button)
	}

	return buttons[:]
}

@(private = "file")
input_to_button :: proc(input: string) -> (button: Button, err: Day_Five_Error) {
	opening_bracket_index := strings.index_rune(input, '[')
	closing_bracket_index := strings.index_rune(input, ']')

	if opening_bracket_index == -1 || closing_bracket_index == -1 {
		return {}, .No_Bracket_Founded
	}

	value := input[opening_bracket_index + 1:closing_bracket_index]
	input_type := get_input_type(value) or_return
	return Button{type = input_type}, nil
}

@(private = "file")
get_input_type :: proc(input: string) -> (type: Button_Type, err: Day_Five_Error) {
	switch (input) {
	case "bksp":
		return Bksp_Type{}, nil
	case "oct":
		return Oct_Type{}, nil
	}

	arrow_index := strings.index(input, "->")
	if (arrow_index != -1) {
		from, from_ok := strconv.parse_int(input[:arrow_index])
		// +1 to account for the > in ->
		// Another +1 to just go to the to value so after ->
		to, to_ok := strconv.parse_int(input[arrow_index + 2:])
		if !from_ok || !to_ok {
			return nil, .Not_A_Number
		}

		return Swap_Type{from = from, to = to}, nil
	}

	if (input[0] == '*' || input[0] == '/') {
		factor, factor_ok := strconv.parse_int(input[1:])
		if !factor_ok {
			return nil, .Not_A_Number
		}
		return Multiply_Type{factor = factor} if input[0] == '*' else Division_Type{divisor = factor},
			nil
	}

	value, value_ok := strconv.parse_int(input)
	if !value_ok {
		return nil, .Not_A_Number
	}

	return Start_Type{value = value}, nil
}

@(private = "file")
solve_part_two :: proc(content: string) -> (result: string, err: os.Error) {
	return "", nil
}


@(test)
day_five_part_one_test :: proc(t: ^testing.T) {
	inputs := []string{"[9] [*9] [/2] [1->9] [oct] [bksp]"}
	expecteds := []string{"4268"}

	length := len(inputs)

	for i in 0 ..< length {
		input := inputs[i]
		expected := expecteds[i]

		result, err := solve_day_five(1, input)
		defer delete(result)

		testing.expect_value(t, err, nil)
		testing.expect_value(t, result, expected)
	}
}
