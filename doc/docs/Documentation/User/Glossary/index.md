# Glossary 

`SLOTH` provides a variety of quantities that are used to specify [Variable](../Variables/index.md) and [Coefficients](../Coefficients/index.md).

Each quantity is managed by the C++ structure `GlobalQuantity`. A `GlobalQuantity` is defined by

- a type (`SLOTH` C++ type `GlossaryType`), 
- a unit (`SLOTH` C++ type `GlobalUnit`),
- a description (C++ type `std::string`).

!!! example "Definition of a quantity that refers to the temperature"

    ```c++
    static const GlossaryQuantity T = GlossaryQuantity(GlossaryType::Temperature, GlossaryUnit::Kelvin, "Temperature");
    ```

    In this example, the quantity `T` is a temperature defined with the type `GlossaryType::Temperature` and the unit `GlossaryUnit::Kelvin`.

Users can access to a predefined list of quantities in the namespace `Glossary`, where a quantity `Q` is simply defined as `Glossary::Q`. 

Quantities used by custom integrators are defined by a name with `CustomQuantity("Name")` (type `GlossaryType::Custom`): see [Extending SLOTH](../Extensions/index.md#quantities).
Here, these quantities are grouped by physical problems. 


=== "Phase-field quantities"

    The following quantities are dedicated to phase-field equations. 


    | Quantity              | Type                | Unit                          | Description                 |
    | --------------------- | ------------------- | ----------------------------- | --------------------------- |
    | PhaseField            | PhaseField          | -                             | PhaseField variable         |
    | Mobility              | Mobility            | m$`^3`$.J$`^{-1}`$.s$`^{-1}`$ | Mobility coefficient        |
    | ChemicalPotential     | ChemicalPotential   | J.mol$`^{-1}`$                | Chemical potential variable |
    | SurfaceTension        | SurfaceTension      | J.m$`^{-2}`$                  | Surface tension             |
    | Capillary             | Capillary           | J.m$`^{-1}`$                  | Capillary coefficient       |
    | FreeEnergy            | FreeEnergy          | -                             | Free energy function $`f(u)`$, or $`f(u, \nabla u)`$ if [variational](../Coefficients/index.md#variational) |
    | GradEnergy            | GradientEnergy      | -                             | Gradient energy function $`g(\nabla u)`$, only used for the [energies of the system](../PostProcessing/index.md#energies) |
    | InterpolationFunction | PhaseFieldPotential | -                             | Interpolation function      |
    | Nucleus               | PhaseField          | -                             | Nucleus seed                |
    | GrandPotential        | GrandPotential      | -                             | Grand-potential density $`\omega(\eta, \mu)`$ of the [grand-potential model](../MultiPhysicsCouplingScheme/Problems/PDEs/index.md#grand-potential) |



=== "Thermal quantities"

    The following quantities are dedicated to heat transfer equation. 

    | Quantity      | Type          | Unit                               | Description            |
    | ------------- | ------------- | ---------------------------------- | ---------------------- |
    | Temperature   | Temperature   | K                                  | Temperature            |
    | Conductivity  | Conductivity  | J.s$`^{-1}`$.m$`^{-1}`$.K$`^{-1}`$ | Thermal conductivity   |
    | Concentration | Concentration | mol.m$`^{-3}`$                     | Concentration variable |
    | Cp            | Heat capacity | J.K$`^{-1}`$                       | Heat capacity          |
    | Cpm           | Heat capacity | J.mol$`^{-1}`$.K$`^{-1}`$          | Molar heat capacity    |



=== "Mass diffusion quantities"
    The following quantities are dedicated to mass diffusion equations.

    | Quantity               | Type              | Unit                              | Description                          |
    | ---------------------- | ----------------- | --------------------------------- | ------------------------------------ |
    | MoleFraction           | MolarFraction     | -                                 | Molar fraction variable              |
    | Concentration          | Concentration     | mol.m$`^{-3}`$                    | Concentration variable               |
    | Diffusivity            | Diffusivity       | m$`^{2}`$.s$`^{-1}`$              | Mass diffusion coefficient           |
    | InterDiffusionMobility | Mobility          | mol.m$`^2`$.J$`^{-1}`$.s$`^{-1}`$ | Inter-diffusion mobility coefficient |
    | ChemicalPotential      | ChemicalPotential | J.mol$`^{-1}`$                    | Chemical potential variable          |
     

=== "CALPHAD quantities"
    The following quantities are dedicated to CALPHAD problems.

    | Quantity          | Type                   | Unit                              | Description                          |
    | ----------------- | ---------------------- | --------------------------------- | ------------------------------------ |
    | Temperature       | Temperature            | K                                 | Temperature                          |
    | Pressure          | Pressure               | Pa                                | Pressure                             |
    | MoleNumber        | Mole                   | Mole                              | Mole number                          |
    | MoleFraction      | MolarFraction          | -                                 | Molar fraction variable              |
    | SiteFraction      | SiteFraction           | -                                 | Site fraction variable               |
    | Mobility          | Mobility               | mol.m$`^2`$.J$`^{-1}`$.s$`^{-1}`$ | Inter-diffusion mobility coefficient |
    | ChemicalPotential | ChemicalPotential      | J.mol$`^{-1}`$                    | Chemical potential variable          |
    | MolarGibbsEnergy  | ThermodynamicPotential | J.mol$`^{-1}`$                    | Molar Gibbs free energy              |
    | GibbsEnergy       | ThermodynamicPotential | J                                 | Gibbs free energy                    |
    | MolarEnthalpy     | ThermodynamicPotential | J.mol$`^{-1} `$                   | Molar Enthalpy                       |
    | Enthalpy          | ThermodynamicPotential | J                                 | Enthalpy                             |
    | DrivingForce      | ThermodynamicPotential | J                                 | Driving force in J                   |
    

=== "Source and advection quantities"

    The following quantities are dedicated to source terms and to the advection of a variable by an imposed velocity field (see the [`SourceTerm`, `Advection` and `SplitAdvection` integrators](../MultiPhysicsCouplingScheme/Problems/PDEs/index.md#integrators)).

    | Quantity   | Type       | Unit | Description                                                         |
    | ---------- | ---------- | ---- | ------------------------------------------------------------------- |
    | SourceTerm | SourceTerm | -    | Source term of an equation                                          |
    | Velocity_X | Velocity   | -    | Advection velocity, x (or r) component (ID 0)                       |
    | Velocity_Y | Velocity   | -    | Advection velocity, y (or z) component (ID 1)                       |
    | Velocity_Z | Velocity   | -    | Advection velocity, z component (ID 2)                              |
    | VelocityPrefactor | VelocityPrefactor | - | Prefactor $`\alpha`$ of a gradient velocity $`\mathbf{v} = \alpha\nabla a`$ |
    | Inflow     | Inflow     | -    | Value of the advected variable entering the domain (open boundaries) |
    | LatentHeat | LatentHeat | -    | Latent heat $`L`$ of the linear form $`L\,\partial\varphi/\partial t`$ of the `LatentHeat` integrator |
    | RelaxationTime | RelaxationTime | - | Relaxation time $`\tau`$ of the `RelaxationTimeDerivative` integrator |

    The three velocity quantities share the type `GlossaryType::Velocity` and are distinguished by their ID, which is the index of the component.

=== "System quantities"

    The following quantities are dedicated to miscalleneous problems.

    | Quantity   | Type   | Unit | Description                                                           |
    | ---------- | ------ | ---- | --------------------------------------------------------------------- |
    | MPI        | System | -    | MPI variable to visualize the MPI rank over the mesh                  |
    | Coordinate | System | -    | Spatial coordinate variable                                           |
    | Default.   | System | -    | Default quantity (used to define default coefficients in integrators) |