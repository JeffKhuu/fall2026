#set page(
  paper: "us-letter",
  margin: (x: 0.85in, y: 0.85in),
  numbering: "1 of 1",
)

#set text(
  font: "New Computer Modern",
  size: 10.5pt,
)

#set par(
  justify: true,
  leading: 0.65em,
)

#show heading.where(level: 1): it => block(
  above: 1.4em,
  below: 0.8em,
  [
    #set text(size: 12.5pt, weight: "bold")
    #it.body
    #v(-0.4em)
    #line(length: 100%, stroke: 0.75pt + black)
  ],
)

#show heading.where(level: 2): it => block(
  above: 1.15em,
  below: 0.55em,
  text(size: 11pt, weight: "bold", it.body),
)

// Title Block
#align(center)[
  #text(size: 16pt, weight: "bold")[MA PH 251 Practice Final]
]


// ============================================================================
// ============================================================================

== Problem 1 
Consider the linear second-order ordinary differential equation:
$ 2x^2 y'' + x y' - (x + 1) y = 0 $

+ Show that $x_0 = 0$ is a regular singular point of the differential equation.
+ Using the method of Frobenius, assume a series solution of the form $y(x) = sum_(n=0)^oo a_n x^(n+r)$ (with $a_0 != 0$) to derive the indicial equation and determine its roots $r_1$ and $r_2$.
+ Determine the recurrence relation for the coefficients $a_n$ in terms of $r$.
+ Write out the first three non-zero terms for each of the two linearly independent Frobenius series solutions valid for $x > 0$.

#v(0.4em)

== Problem 2 
Consider the Cauchy problem for the quasi-linear first-order partial differential equation:
$ u (partial u)/(partial x) + (partial u)/(partial y) = 1, quad u(x, 0) = 2x $

+ Verify that the initial curve is non-characteristic (satisfies the transversality condition).
+ Set up and solve the characteristic system of ordinary differential equations to obtain the parametric equations for $x(s, x_0)$, $y(s, x_0)$, and $u(s, x_0)$.
+ Eliminate the parameters to find the explicit solution $u(x, y)$.
+ State the region in the $x y$-plane containing the initial curve where this solution remains smooth and well-defined.

#v(0.4em)

== Problem 3 
Consider the following initial-boundary value problem for the one-dimensional heat equation on a rod of length $pi$ with insulated ends:
$ cases(
  u_t = 2 u_(x x)\, & 0 < x < pi\, quad t > 0,
  u_x (0, t) = 0\, quad u_x (pi, t) = 0\, & t > 0,
  u(x, 0) = x\, & 0 <= x <= pi
) $

+ Use the method of Separation of Variables, $u(x, t) = X(x) T(t)$, to reduce the PDE and boundary conditions into two ordinary differential equations.
+ Solve the resulting Sturm–Liouville eigenvalue problem for $X(x)$, explicitly considering all three cases for the separation constant ($lambda < 0$, $lambda = 0$, and $lambda > 0$).
+ Construct the formal series solution $u(x, t)$ and compute all Fourier coefficients explicitly.
+ Determine the steady-state temperature distribution $lim_(t -> oo) u(x, t)$.


== Problem 4 
Find the general power series solution about the ordinary point $x_0 = 0$ for the linear second-order ordinary differential equation:
$ y'' - x y' - y = 0 $
State the recurrence relation and write out the first three non-zero terms of each of the two linearly independent solutions.

#v(0.4em)

== Problem 5 
For each of the following linear second-order ordinary differential equations, identify all ordinary points and classify every finite singular point as either a *regular singular point* or an *irregular singular point*. Justify your classifications.

+ $x^2 (x - 3)^2 y'' + (x - 3) y' + 2y = 0$
+ $(x^2 - 1)^2 y'' + (x + 1) y' - y = 0$

#v(0.4em)

== Problem 6 
Rewrite each of the following linear second-order ordinary differential equations in *self-adjoint (Sturm–Liouville) form*, $(d)/(d x) (p(x) y') + q(x) y = 0$, clearly stating the integrating factor used in each case.

+ $(1 - x^2) y'' - x y' + lambda y = 0, quad -1 < x < 1$
+ $x y'' + (1 - x) y' + lambda y = 0, quad x > 0$

#v(0.4em)

== Problem 7 
Consider the non-exact first-order ordinary differential equation:
$ (x^2 + y^2 + x) d x + x y d y = 0 $

+ Write down the quasi-linear first-order partial differential equation that an integrating factor $mu(x, y)$ must satisfy so that $mu(x, y)(x^2 + y^2 + x) d x + mu(x, y) x y d y = 0$ is exact.
+ Use the Method of Characteristics on this PDE to find a non-trivial integrating factor $mu(x, y)$, and verify that the resulting equation is exact.

#v(0.4em)

== Problem 8 
Consider the following initial-boundary value problem for the wave equation on a semi-infinite string:
$ cases(
  u_(t t) = 4 u_(x x)\, & x > 0\, quad t > 0,
  u(0, t) = 0\, & t >= 0,
  u(x, 0) = x^2\, quad u_t (x, 0) = 4x\, & x > 0
) $

+ Using an appropriate extension of the initial data to $x < 0$, write down d'Alembert's solution $u(x, t)$ valid for $x > 0$ and $t > 0$.
+ Evaluate $u(1, 2)$.
