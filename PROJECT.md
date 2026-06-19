# Assignment tasks

The implementation will adhere to the Befunge-93 language definition as it is desribed by the Esolang wiki: <br>
https://esolangs.org/wiki/Befunge

Formal project requirements are described in the general assignment available at: <br>
https://courses.fit.cvut.cz/NI-AFP/semester-project.html

These regard mainly the mandatory implementation of tests, documentation and correct separation of GUI and core logic.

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

The project is a GUI application. User interface is implemented via the Haskell `monomer` library: <br>
https://hackage.haskell.org/package/monomer <br>
https://github.com/fjvallarino/monomer

Initially, this example application from the librarys author was used as a reference: <br>
https://github.com/fjvallarino/monomer-starter

For filesystem insteraction `tinyfiledialogs` were used: <br>
https://hackage.haskell.org/package/tinyfiledialogs

Other elements and utilities used in the application can be viewed in `package.yaml` under `dependencies`
and in `stack.yaml` under `extra-deps`.

## General remarks

The implementation description above may be adjusted within reasonable boundaries in clearly justified situations or extended.
