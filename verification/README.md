# A uniform return bound for eleven radial examples

For the eleven scalar gains in [radial_inputs.csv](radial_inputs.csv), the **ideal** return satisfies $|\xi^+|\le 0.45|\xi|$ on each listed test interval. These coefficients were fitted in the original `rich` experiments. They are frozen here so the calculation is independent of later changes to gain selection. This result uses the known differential equations. It covers neither the quadratic feedback in the demo nor any of the chaotic examples.

Run `python verification/verify_radial.py` from the repository root with Python 3.10 or newer. The standard library suffices. The script checks parameter inequalities, bounds definite integrals by rational sums and writes [radial_bounds.csv](radial_bounds.csv). An optional `--cycle .` check requires `h5py` and the **original** local `data/legacy/rich/*_result.mat` files. The check also accepts the original `output/rich/` location in older checkouts. Neither directory is required for the bundled proof. A newly trained controller needs its own verification.

## Radial coordinates

The [system definitions](../src/systems/makeSystem.m) use $x=Sy$ with $S=I$ for a circle and $S=\left[\begin{smallmatrix}a&\mathrm{skew}\\0&b\end{smallmatrix}\right]$ for an ellipse, where $a,b>0$. In the polar coordinates of $y$, let $d=r-1$, $h=r_{\mathrm{outer}}-1$, $\gamma$ denote shear, and $\beta$ the physical input scale. At the positive crossing of $x_2=0$, $d_0=\xi/a$. With the input held until the next positive crossing,

$$
\dot d=\alpha(1+d)(h-d)d+\beta K\xi,\qquad
\dot\theta=\omega+\gamma d.
$$

The open-loop transverse multiplier is $\exp(2\pi\alpha h/\omega)>1$. At $\xi=0$ the target is invariant. Fix $0<|\xi|\le R$ for the listed test radius $R$. Each gain satisfies $|K|R\le 1.12186444<1.25$, so clipping is inactive.

## Bounding the next crossing

Write $s=d/d_0$, $D=R/a$, $C=-a\beta K$, $g(d)=\alpha(1+d)(h-d)$. Then $s(0)=1$ and $\dot s=g(d)s-C$. On $-0.45\le s\le 1$, $|d|\le D<1$ and

$$
L=\alpha(h-|h-1|D-D^2)\le g(d)\le U=\alpha(h+|h-1|D),
\qquad w_\pm=\omega\pm|\gamma|D.
$$

The script checks $0<L\le U<C$ and $w_->2\omega/3$. Thus $s$ decreases strictly and $\theta$ increases strictly. Extend the held input until $s=-0.45$ for the comparison. The angle accumulated on reaching $s=t$ is

$$
\Theta(t)=\int_t^1 \frac{\omega+\gamma d_0 s}{C-g(d_0s)s}\,ds.
$$

Bounding positive and negative $s$ separately gives

$$
\Theta(0)\le w_+\int_0^1\frac{ds}{C-Us},
\qquad
\Theta(-0.45)\ge w_-\left(\int_{-0.45}^0\frac{ds}{C-Us}+\int_0^1\frac{ds}{C-Ls}\right).
$$

Each comparison integrand is increasing. Use 256 equal subintervals per integral, right sums for upper bounds and left sums for lower bounds. The script rounds terms outward to multiples of $10^{-12}$ using rational arithmetic. It checks the ODE parameters both as written decimals and as binary64 numbers. Fitted coefficients are evaluated at their stored binary64 values.

Across all eleven rows, $\Theta(0)\le 6.01792476 < 2\pi < 6.29724310 \le\Theta(-0.45)$. The crossing at $\pi$ is in the opposite direction. At $2\pi$ we obtain $-0.45<s<0$, so $\xi^+=\xi s$. This proves invariance of the interval and the repeated bound $|\xi_k|\le 0.45^k|\xi_0|$.

Between crossings the distance to the orbit is at most $\|S\|_2|\xi_k|/a$. Each flight lasts between $2\pi/w_+$ and $2\pi/w_-$. This gives exponential orbital convergence from the section under exact event detection, exact measurement and the specified sample-and-hold law. Numerical integrations need not satisfy the same bound near roundoff or integration error.

## Relation to the residual test

For the scalar dictionary $z=\xi$, set $A_K=A+B_0K$, $b_K=|\widetilde B K|$. Since the true closed-loop ratio lies in $[-0.45,0]$, a conservative bound on the residual divided by $|\xi|$ is

$$
\bar c_K=\max\{|A_K|,|-0.45-A_K|\}+b_KR,\qquad
\epsilon_R=\bar c_K+b_KR.
$$

The largest outward bound on $|A_K|+\epsilon_R$ is 0.91545575. With $P=Q/(1-A_K^2)$ for $Q>0$, the Lyapunov margin is $P[1-(|A_K|+\epsilon_R)^2]>0$. This is a consequence of the dynamical comparison for fixed gains. It supplies no data-only guarantee for arbitrary inputs.
