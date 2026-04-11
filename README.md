### Bc. Martin Jabůrek, jaburma1

## NI-AFP Semester project <br> *Interactive Befunge interpreter in Haskell*

The Esolang wiki (sourced below) describes the Befunge programming language in the following way:

*Befunge is a two-dimensional esoteric programming language invented in 1993 by Chris Pressey with the goal of being as difficult to compile as possible. Code is laid out on a two-dimensional grid of instructions, and execution can proceed in any direction of that grid.*

The goal of this project is to implement an interactive GUI interpreter of the original <b>Befunge-93</b> esoteric programming language capable of not only running Befunge programs, but also providing other capabilities to customize the way programs can be edited and controlled.

# Assignment tasks

The implementation will adhere to the Befunge-93 language definition as it is desribed by the Esolang wiki:<br>
https://esolangs.org/wiki/Befunge

Formal project requirements are described in the general assignment available at: <br>
https://courses.fit.cvut.cz/NI-AFP/semester-project.html

Specifics of key parts of the project are described in the following sections.

## Capabilities

The interpreter will be capable of the following key operations:

- Befunge programs will be possible to edit from the main playfield grid view. Navigation through the playfield will be done via arrow or mouse controls.

- Not only will written programs be possible to simply execute, but the editor will also provide a stepping option, going one instruction at a time manually, and stepping through on a timer instead of doing the whole execution at once.

- Programs will be possible to save and load as text files with appropriate validation.

## GUI characteristics

- The whole program will function as a window application with fixed size.

- The graphical user interface will contain subviews for key elements of the interpreter. Those are:
    - The playfield
    - Stack
    - Text inputs
    - Text outputs
    - Runtime information (such as current execution mode, program counter direction and position, etc.)

- Other aspects will be available via a standard menu (burger menu or another typically used kind).

- The graphical aspects of the user interface are purposefully left unspecified. Nontheless the ease of use of the resulting application must be ensured.

## Tools

TODO

## General remarks

The implementation description above may be adjusted within reasonable boundaries in clearly justified situations or extended.

## License

Just like tasks assigned during the semester, this project is licensed under the MIT License (see [LICENSE](LICENSE)).
