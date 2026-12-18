---
icon: simple/sympy
---

# Sympy

`SLOTH` provides an interface with the Python library for symbolic mathematics [Sympy](https://docs.sympy.org/latest/index.html) to handle physical properties with [`Coefficient`](../../Documentation/User/Coefficients/index.md). 

!!! warning "Installing Sympy"
    Sympy is a mandatory prerequisite to build SLOTH. 
    Please ensure that [Sympy](https://docs.sympy.org/latest/index.html) is well installed.

This page presents the instructions for installing this dependency.

## __Sympy__

The Python script `GenerateCoefficient.py` (see the `script` folder in the `SLOTH` repository) used to build [coefficients](../../Documentation/User/Coefficients/index.md) from a mathematical expression is built on top of `Sympy`.

To install `Sympy` and use the Python script `GenerateCoefficient.py`, the following instruction can be run in a terminal:

```bash
pip install Sympy
```

Users are free to use other installation procedures as described in [the Sympy website](https://docs.sympy.org/latest/install.html).