# Code quality 

## Static code analyis

[CppLint]() is used to check code quality according to Google's C++ style guide.

CppLint is a static code checker that can be easily installed from PyPI:

```bash
pip install cpplint
```

The options considered for static code analysis are placed in the file `CPPLINT.cfg`, available in the root of the SLOTH repository:

- `linelength=100` to set the maximum allowed line length for your code (the same limit is used by `.clang-format`),
- `filter=-runtime/references,-runtime/string,-build/header_guard,-build/include` and `filter=-whitespace/indent_namespace`: project conventions,
- `filter=-readability/check`: this check concerns the `CHECK_EQ`-like macros of Google Test, not those of Catch2 used by the unit tests,
- `filter=-build/c++17`: SLOTH is a C++20 code and uses C++17 headers such as `<filesystem>`.

The file `tests/CPPLINT.cfg` adds `filter=-build/namespaces` for the test cases, which use `using namespace Sloth2D;` (or `Sloth1D`, `Sloth3D`) for readability.

In practice, after loading the SLOTH environement file, using the CMake target  `lint` enables to run the static code analysis:

```bash
make lint
```


## Non-regression tests

### Declaring a test {#create_test}

A test is declared in the `CMakeLists.txt` of its folder with `create_test`, which compiles the `main.cpp` of the folder and runs it with a given number of MPI processes. The options passed after the number of processes are given to the executable. With `MAIN <file>`, another source file is compiled: several tests can then share the same `main.cpp` with different options, for instance a uniform mesh and its version with Adaptive Mesh Refinement:

```cmake
# tests/Studies/sintering/test1_amr/CMakeLists.txt: same main.cpp as test1, with AMR
create_test("Sintering2Dtest1AMR" "Sintering2Dtest1AMR" FALSE "2D EXE CHAC AMR" 2
            MAIN ../test1/main.cpp --amr -n 50 -al 2)
```

### Long simulations {#long_tests}

The tests run by the continuous integration are short. The long simulations used to compare `SLOTH` with the literature (sintering, spinodal decomposition and Ostwald ripening benchmarks) are declared in the same `CMakeLists.txt`, but registered with CTest only with the CMake options `SINTERING_LONG_TESTS`, `SPINODAL_LONG_TESTS` and `OSTWALD_LONG_TESTS` (`OFF` by default). They have the label `LONG`, use 4 MPI processes each and run in their own directory:

```bash
cmake -DSPINODAL_LONG_TESTS=ON -DSINTERING_LONG_TESTS=ON -DOSTWALD_LONG_TESTS=ON ..
ctest -L LONG -N     # list the long tests
ctest -L LONG        # run them one after the other
```

The script `tests/tools/compare_runs.py`, copied in the build directory of these tests, summarizes the results (number of time-steps, final energy, number of degrees of freedom, wall time) and plots the energy versus time, with the published results if requested (`--refs ref/pfhub_references.json`). These published results are not stored in the `SLOTH` repository: they are downloaded on demand with `tests/tools/fetch_references.py`.

### Comparison of results {#col_compare}

Most of the tests compare the `CSV` files written by a simulation (for instance `time_specialized.csv`) with reference files stored in the `ref` folder of the test. These comparisons are declared in the `CMakeLists.txt` of the test with `create_col_comparison` and run the script `tests/tools/col_compare.py`, column by column, with one of the following errors:

| Error | Definition |
|-------|------------|
| `absolute` | $`\lvert b - a\rvert`$ |
| `relative` | $`\lvert b - a\rvert / \lvert a\rvert`$ |
| `relativeEpsilon` | $`\lvert b - a\rvert / \max(\lvert a\rvert, 10^{-20})`$ |

where $`a`$ is the reference value and $`b`$ the computed one. A test fails if the error exceeds the criterion given in the `CMakeLists.txt` for one value of a compared column. With `relative` and `relativeEpsilon`, $`x/0`$ is a detected difference and $`0/0`$ is not.

!!! warning "The first listed column is not compared"
    The first column of the list given to `create_col_comparison` (for instance `"2;3;5"`) is the abscissa of the comparison (usually the time): it is not compared itself. To compare a column, list it after the abscissa.

### Updating the references {#update_references}

When a development intentionally changes results (a new formula, a more accurate quadrature...), the script `tests/tools/update_references.py` reports and updates the references of the comparison tests, with the criterion of each test. Run the tests first, then:

```bash
# report of all the comparison tests (nothing is modified)
python3 tests/tools/update_references.py -b build

# tests which failed during the last ctest run, whose name matches a regular expression
python3 tests/tools/update_references.py -b build --failed -R AllenCahn

# update the references which differ in the column Density[J.m-3] only
python3 tests/tools/update_references.py -b build --update --columns "Density[J.m-3]"
```

With `--update`, the results are copied on the reference of the source tree (`tests/<...>/ref/<file>`) and on its copy in the build directory, so that the tests pass without configuring again. The other options are:

| Option | Description |
|--------|-------------|
| `-s`, `--source` | source directory (default: read in `CMakeCache.txt`) |
| `--force` | with `--update`: also the tests whose number of rows differs |
| `--prefix-map OLD=NEW` | replace the prefix `OLD` of the paths written by CMake by `NEW`, for a build configured in another directory |

!!! warning "Check the differences before updating"
    The report gives the columns which differ for each test: only update references whose differences are understood, and restrict the update with `-R` and `--columns`.

## Code coverage analysis

Performing code coverage analysis consists of three simple steps:

- Compilling SLOTH in coverage mode
```bash
mkdir build
cd build
source ../envSloth.sh --coverage
make -j N
```
- Running the tests (here, for example, all cases stored in the folder `tests`):
```bash
ctest -j N
```
- Running the CMake target `cc` to generate the code coverage analysis within the Coverage folder:
```bash
make cc
```

!!! warning "Code quality control before contributing"
    It is a prerequisite that both static code analysis and code coverage analysis are conducted prior to the incorporation of new functionalities in SLOTH. The results of these two analyses should get better or at least stay the same.

