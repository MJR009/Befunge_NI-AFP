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

- __String mode__ - 

# TODO important terms (playfield, ...)

## Build and run

# TODO
# TODO describe DEPENDENCIES # they can be viewed in the `.gitlab-ci.yml` file

## Usage

# TODO

## Documentation

# TODO

## License

Just like tasks assigned during the semester, this project is licensed under the MIT License (see [LICENSE](LICENSE)).
