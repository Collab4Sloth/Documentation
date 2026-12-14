
# Fission gas

The following examples are used to verify the grand-potential phase-field model[@aagesen2018grand] of `SLOTH` and its application to the fission gas bubbles of the nuclear fuel UO$`_2`$[@aagesen2019phase][@kim2022modeling]:

- **Example 1:** Relaxation of a particle on a grain boundary, multi-well and grand-potential models, dihedral angle ([documentation](example1/index.md))
- **Example 2:** Diffusion-controlled growth of a plate, growth constant and conservation of the solute, conservative BDF2 scheme ([documentation](example2/index.md))
- **Example 3:** Two intergranular bubbles in a bicrystal, staged and monolithic schemes ([documentation](example3/index.md))
- **Example 4:** Bubbles in a 2D polycrystal with adaptive mesh refinement ([documentation](example4/index.md))
- **Example 5:** Bubbles on the faces and triple lines of a 3D hexagonal polycrystal, full cell and half cell ([documentation](example5/index.md))
- **Example 6:** Bubbles in a random 3D polycrystal, bubbles on the corners and seeds read from an external file ([documentation](example6/index.md))
- **Example 7:** Conservation in a periodic 3D box ([documentation](example7/index.md))

In the grand-potential model, the order parameters of the grains and of the bubbles follow Allen-Cahn equations and the species (vacancies, gas atoms) are described by their chemical potentials. Each example can be solved with a partitioned coupling of the order parameters and of the chemical potentials (staged scheme), or with all the variables in the same Newton iterations (monolithic scheme, see [How to use the monolithic grand-potential scheme?](../../../Documentation/User/MultiPhysicsCouplingScheme/Problems/PDEs/index.md#grand-potential)).

All examples are automatically executed as part of the `SLOTH` continuous integration (CI) pipeline, with short simulation times. The 3D examples are registered with the CMake option `FISSIONGAS_3D_TESTS`, and the examples 4 and 6 require `SLOTH` built with Voro++.

!!! info "Additional examples"
    This list is not exhaustive. Additional examples and their documentation will be added as new verification cases become available.
