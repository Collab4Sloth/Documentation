
# Mechanics

The following examples are used to verify the basic mechanical features of `SLOTH` and their coupling with the phase-field models. They prepare the future coupling with mechanical behaviours provided by MFEM-MGIS: the displacement is split into scalar variables coupled by the `LinearElasticity` integrator, and the mechanical quantities needed by the other equations (elastic energy, hydrostatic stress) are projected on nodal variables.

- **Example 1:** Linear elasticity of a bi-material cantilever beam, after MFEM example 2 ([documentation](example1/index.md))
- **Example 2:** Stress-assisted diffusion around a pore, Larché-Cahn equilibrium and Kirsch solution ([documentation](example2/index.md))
- **Example 3:** Bi-material bar with a diffuse interface: Cahn-Hilliard equilibrium profile and elasticity with a phase-dependent stiffness ([documentation](example3/index.md))
- **Example 4:** Homogeneous damage of a bar under uniaxial tension, analytical response of the AT2 phase-field model of fracture ([documentation](example4/index.md))
- **Example 5:** Regularized profile of a crack, exponential profile and energy of the AT2 model ([documentation](example5/index.md))
- **Example 6:** Crack propagation under the surfing boundary condition of Hossain et al., velocity of the crack and energy balance $`J=\Gamma`$ ([documentation](example6/index.md))

All examples are automatically executed as part of the `SLOTH` continuous integration (CI) pipeline.

!!! info "Additional examples"
    This list is not exhaustive. Additional examples and their documentation will be added as new verification cases become available.
