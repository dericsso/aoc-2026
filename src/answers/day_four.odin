// TODO: Solve Day four
package answers

import "core:fmt"
import "core:os"
import "core:strings"
import "core:testing"

solve_day_four :: proc(part: u8, content: string) -> (string, os.Error) {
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
	barcodes := strings.split(content, "\n")
	defer delete(barcodes)

	return "", nil
}

@(private = "file")
solve_part_two :: proc(content: string) -> (result: string, err: os.Error) {
	return "", nil
}

// @(test)
// day_four_part_one_test :: proc(t: ^testing.T) {
// 	inputs := []string{"""
//   rgbrgbrgbr
//   ?rv
//   o??v???y
//   ??bg?v??
//   ??b?????
//   ???
//   """}
// 	expecteds := []string{"16"}
//
// 	length := len(inputs)
//
// 	for i in 0 ..< length {
// 		input := inputs[i]
// 		expected := expecteds[i]
//
// 		result, err := solve_day_three(1, input)
// 		defer delete(result)
//
// 		testing.expect(
// 			t,
// 			result == expected,
// 			fmt.tprintf("Expected: %s | Received: %s", expected, result),
// 		)
//
// 	}
// }
