### Bc. Martin Jabůrek, jaburma1

## NI-AFP Semester project <br> *Interactive Befunge interpreter in Haskell*

The ([Esolang wiki](https://esolangs.org/wiki/Befunge)) describes the Befunge programming language in the following way:

*Befunge is a two-dimensional esoteric programming language invented in 1993 by Chris Pressey with the goal of being as difficult to compile as possible. Code is laid out on a two-dimensional grid of instructions, and execution can proceed in any direction of that grid.*

The goal of this project is to implement an interactive GUI interpreter of the original <b>Befunge-93</b> esoteric programming language capable of not only running Befunge programs, but also providing other capabilities to customize the way programs can be edited and controlled.

## Key definitions

- __Playfield__ - An 80x25 grid of individual cells capable of holding one character instructions The playfield works as a torus, wrapping around itself at its borders.
- __Cell__ - One element capable of holding a character. The original language definition defines this as capable of holding an ASCII character, but for the purposes of generalization and the `p` instruction, this application allows the use of other character.
- __Instruction__ - An ASCII character, which triggers a unique functionality during execution. For a list of available instructions, refer to the Esolang wiki or the list lower in this file. Non-instruction cells act as comments, having no effect on the execution, except in string mode.
- __Program counter__ - The coordinates of the currently selected cell in the playfield. When executing, the program counter continues in the current direction until an instruction changes it, thus having inertia. Execution always begins in the top-leftmost cell with coordinate (0, 0).
- __Program counter direction__ - The way the program counter inertia carries control flow forward. Execution always begins with the program counter traveling to the right.
- __String mode__ - Mode triggered by the `"` instruction, causing all read characters to be pushed to the runtime stack, until the next `"` instruction is encountered.

### Befunge-93 instructions

The following are recognized instructions in this interpreter. This description is directly taken over from the wiki:

- `+` - Addition: Pop two values a and b, then push the result of a+b
- `-` - Subtraction: Pop two values a and b, then push the result of b-a
- `*` - Multiplication: Pop two values a and b, then push the result of a*b
- `/` - Integer division: Pop two values a and b, then push the result of b/a, rounded down. According to the specifications, if a is zero, ask the user what result they want.
- `%` - Modulo: Pop two values a and b, then push the remainder of the integer division of b/a.
- `!` - Logical NOT: Pop a value. If the value is zero, push 1; otherwise, push zero.
- `\`` - Greater than: Pop two values a and b, then push 1 if b>a, otherwise zero.
- `>` - PC direction right
- `<` - PC direction left
- `^` - PC direction up
- `v` - PC direction down
- `?` - Random PC direction
- `_` - Horizontal IF: pop a value; set direction to right if value=0, set to left otherwise
- `|` - Vertical IF: pop a value; set direction to down if value=0, set to up otherwise
- `"` - Toggle stringmode (push each character's ASCII value all the way up to the next ")
- `:` - Duplicate top stack value
- `\` - Swap top stack values
- `$` - Pop top of stack and discard
- `.` - Pop top of stack and output as integer
- `,` - Pop top of stack and output as ASCII character
- `#` - Bridge: jump over next command in the current direction of the current PC
- `g` - A "get" call (a way to retrieve data in storage). Pop two values y and x, then push the ASCII value of the character at that position in the program. If (x,y) is out of bounds, push 0
- `p` - A "put" call (a way to store a value for later use). Pop three values y, x and v, then change the character at the position (x,y) in the program to the character with ASCII value v
- `&` - Get integer from user and push it
- `~` - Get character from user and push it
- `@` - End program
- `0` to `9` - Push corresponding number onto the stack

## Build and run

The application is buildable as a stack project. To build use:

`stack build`

To run use:

`stack run`

When the application is opened, you can expect a single static window to appear. All functionality (except filesystem interaction) is available through this window.

### Testing

To run the included tests use:

`stack test`

Broad manual testing was also performed to check UI functionality a ease of use.

## Dependencies

This application uses a good amount of external libraries. Haskell libraries and dependecies can be viewed in `package.yaml` and `stack.yaml` files under `dependencies` and `extra-deps` respectively.

This application was developed on Ubuntu 26.04 LTS. The following libraries may need to be installed by `apt` or similar installation utility:
- `libsdl2-dev`
- `libglew-dev`
- `libgl1-mesa-dev`
- `pkg-config`
- `libfreetype6-dev`

## Usage

When ran the application consists of a single static window with keyboard and mouse interaction possible. Initially the application is in "edit" mode with the top-leftmost cell of the playfield selected.

At the top, the playfield takes up the majority of the screen. You can navigate it via arrow keys or by mouse clicks. Using backspace, delete and enter keys to move is also an option. To enter instructions into the playfield, simply write with a cell selected. Note that you may have selected other parts of the program such as the input field. The cell selected is clearly denoted as the center of the orange cross.

Below the playfield there are input and output fields, used for IO of the actual Befunge programs. The input field can be written into while the output field is read only. Both of them can be scrolled vertically and horizontally.

Next is the runtime stack, which shows the stack values with the top on the right and bottom on the left. The stack also grows to the right. When to full to fit the screen, it becomes able to scroll horizontally.

The lowest part of the screen is where all the general interaction takes place. There is quite a lot of elements. The following bullet pointes describe each from left to right:
- A non-interactive cell which shows a "zoom" of the currently focused character by the program counter, otherwise at the center of the orange cross.
- File system interaction. With both buttons programs can be saved or loaded the same way as in any typical desktop application. Note that having the file system selection window open disables all other interaction until a file is selected or the choice cancelled. Saving and loading programs is only available in "edit" mode.
- "edit" mode trigger button. In this mode all program editing interaction is enabled, editing writing and navigating the playfield, etc. From this mode programs can be stepped or run.
- "walk" mode trigger button. In walk mode the program can be stepped by the neighbouring STEP button. To terminate the mode, either enter "edit" mode again by pressing its button or step up to the `@` instruction.
- "run" mode trigger button. In run mode the program is stepped in regular intervals up until it reaches the end of execution by `@` or is manually stopped by the STOP button. The time it takes to take a step can be set by the neigbouting numeric text window. The interval selected is in seconds. Note that anything below 0.01 seconds is forced to this value, making it the fastest the program can be run, for example by selecting 0.
- Runtime information including the current program counter coordinate and during runtime the current direction, denoted by either `>`, `<`, `^` or `v`, reflecting the actual instructions and the mode which is either "normal" mode for standard execution or "string" mode when the `"` instruction is encountered.

## Sample programs

For sample programs, refer to the `samples` subdirectory. Most of the examples here are taken from the Esolangs wiki.

### Known limitations

There are some aspects of the application where the behaviour was difficult to make right. Known ones are:

- When using arrow keys to navigate the input field, this also affects the playfield, regardless of focus. This was decided as a small enough detail in comparison to the scope of the fix, that it was kept in code for now.

- Programs cannot be ran at arbitrary speeds. During development it appeared that this caused issues where the execution would act in unexpected and incorrect ways. This is why it was elected to cap the speed at 0.01 second per cell when running a program.

## Documentation

Code contains descriptive comments from which documentation can be generated by using:

`stack haddock afp-befunge --no-haddock-deps --open`

Otherwise this `README.md` and `PROJECT.md` contain description of the applications key aspects.

## License

Just like tasks assigned during the semester, this project is licensed under the MIT License (see [LICENSE](LICENSE)).

The font used in the application can be found in the `assets/fonts` directory and also includes its license in the `OFL.txt` file.
It can also be viewed at https://fonts.google.com/specimen/Courier+Prime?query=courier&preview.script=Latn
