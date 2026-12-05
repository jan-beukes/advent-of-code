package main

import "core:os"
import "core:slice"
import "core:strconv"
import "core:fmt"
import "core:strings"

Button_Kind :: enum {
    Number,
    Mul,
    Div,
    Swap,
    Oct,
    Bksp,
}

Button :: struct {
    kind: Button_Kind,
    val: int,
    from, to: u8,
}

void :: struct{}

parse_buttons :: proc(str: string) -> []Button {
    str := str
    buttons: [dynamic]Button
    for b in strings.split_iterator(&str, " ") {
        b := b[1:len(b)-1]
        switch b[0] {
        case 'o':
            assert(b == "oct")
            append(&buttons, Button{ kind = .Oct })
        case 'b':
            assert(b == "bksp")
            append(&buttons, Button{ kind = .Bksp })
        case '*':
            val, _ := strconv.parse_int(b[1:])
            append(&buttons, Button{ kind = .Mul, val = val })
        case '/':
            val, _ := strconv.parse_int(b[1:])
            append(&buttons, Button{ kind = .Div, val = val })
        case '0'..='9':
            idx := strings.index(b, "->")
            if idx == -1 {
                val, _ := strconv.parse_int(b)
                append(&buttons, Button{ kind = .Number, val = val })
            } else {
                from, to := b[0], b[idx+2]
                append(&buttons, Button{ kind = .Swap, from = from, to = to })
            }
        }
    }

    return buttons[:]
}

print_buttons :: proc(buttons: []Button) {
    for button in buttons {
        fmt.print("[")
        switch button.kind {
        case .Number: fmt.print(button.val)
        case .Mul: fmt.printf("*%d", button.val)
        case .Div: fmt.printf("/%d", button.val)
        case .Swap: fmt.printf("%c->%c", button.from, button.to)
        case .Oct: fmt.print("oct")
        case .Bksp: fmt.print("bksp")
        }
        fmt.print("] ")
    }
    fmt.println()
}

push_button :: proc(val: int, button: Button) -> int {
    val := val
    buf: [128]u8
    switch button.kind {
    case .Number:
        if val == 0 {
            val = button.val
        } else {
            val = 10 * val + button.val
        }
    case .Mul:
        val *= button.val
    case .Div:
        val /= button.val
    case .Bksp:
        val /= 10
    case .Oct:
        val, _ = strconv.parse_int(fmt.bprintf(buf[:], "%o", val))
    case .Swap:
        s := fmt.bprintf(buf[:], "%d", val)
        for &b in buf[:len(s)] {
            if b == button.from {
                b = button.to
            }
        }
        val, _ = strconv.parse_int(s)
    }
    return val
}

search_all_numbers :: proc(results: ^map[int]void, buttons: []Button, max_depth, depth, val: int) {
    if val in results do return
    if max_depth > 0 && depth > max_depth do return

    results[val] = {}

    for button in buttons {
        next_val := push_button(val, button)
        if next_val > 9999 do continue
        search_all_numbers(results, buttons, max_depth, depth + 1, next_val)
    }
}

main :: proc() {
    data, _ := os.read_entire_file(os.stdin, context.allocator)
    content := strings.trim_space(string(data))

    buttons := parse_buttons(content)

    results: map[int]void
    search_all_numbers(&results, buttons, 3, 0, 0)
    sum := 0
    for val in results do sum += val
    fmt.println("Part 1:", sum)

    clear(&results)
    search_all_numbers(&results, buttons, -1, 0, 0)
    sum = 0
    for val in results do sum += val
    fmt.println("Part 2:", sum)
}
