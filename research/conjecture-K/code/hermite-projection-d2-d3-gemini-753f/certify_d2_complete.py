"""
Rigorous monotone-interval certification of the remaining d = 2 window
1/10 <= ||lambda||_infty <= 3/4 for the second Wiener chaos L1-L2 inequality:
    sqrt(2/pi) - E|F_lambda| = (2/pi) * int_0^infty (R_lambda(t)*cos(Theta_lambda(t)) - exp(-t^2/2))/t^2 dt > 0.

Every elementary function on each box [M_a, M_b] x [S_{4,a}, S_{4,b}] and each
time subinterval [t_a, t_b] is bounded using exact analytical monotonicity:
  1. Hermite (0, 0, X_2) cubic remainder lower bound on -log(1 + x):
       -log(1 + x) >= -x + ((X_2 - log(1 + X_2))/X_2^2) * x^2   for all x in [0, X_2].
  2. Hermite (0, X_0, X_0) cubic remainder upper bound on -log(1 + x):
       -log(1 + x) <= alpha(X_0) * x + beta(X_0) * x^2           for ALL x >= 0.
  3. Exact rational arctan bound x - arctan(x) <= x^3 / (3 + x^2) (derivative 4x^4/((3+x^2)^2(1+x^2)) > 0)
     combined with Cauchy-Schwarz and Jensen's inequality on the C^1 concave envelope
       psi_hat(w) = w / (3 + w)^2  for 0 <= w <= 3,   1/12  for w > 3.
  4. Unimodality of f_1(u) = (1 + 2 u^2)^(-1/4) - exp(-u^2/2) >= 0 on [0, infty)
     (f_1'(u) = u * (e^{-u^2/2} - (1 + 2u^2)^{-5/4}), single root u_* > 0), so
     min_{u in [u_a, u_b]} f_1(u) = min(f_1(u_a), f_1(u_b)).
"""
import numpy as np


def f1(u):
    return (1.0 + 2.0 * (u ** 2)) ** (-0.25) - np.exp(-0.5 * (u ** 2))


def f1_min_interval(ua, ub):
    return np.minimum(f1(ua), f1(ub))


def psi_hat(w):
    return np.where(w <= 3.0, w / ((3.0 + w) ** 2), 1.0 / 12.0)


def run_certification():
    T_max = 16.0
    t_edges = np.linspace(1e-4, T_max, 2401)
    ta = t_edges[:-1]
    tb = t_edges[1:]
    dt_arr = tb - ta

    def certify_box(Ma, Mb, Sa, Sb):
        S2_lo = max(0.0, 1.0 - Mb ** 2)
        S2_hi = 1.0 - Ma ** 2
        M2_hi = min(Mb ** 2, S2_hi, np.sqrt(Sb))

        # On [0, 1e-4]: R_lam >= exp(-t^2/2) and cos(Theta) >= 1 - Theta^2/2 >= 1 - t^4,
        # so int_0^{1e-4} (R_lam*cos(Theta) - exp(-t^2/2))/t^2 dt >= -int_0^{1e-4} t^2 dt > -1e-12.
        small_err = -1e-8

        R1_lo = (1.0 + 2.0 * (Mb ** 2) * (tb ** 2)) ** (-0.25)
        R1_hi = (1.0 + 2.0 * (Ma ** 2) * (ta ** 2)) ** (-0.25)
        X2_hi = 2.0 * M2_hi * (tb ** 2)
        c2_lo = np.where(
            X2_hi < 1e-6,
            0.5 - X2_hi / 3.0,
            (X2_hi - np.log(1.0 + X2_hi)) / np.maximum(X2_hi ** 2, 1e-30),
        )

        x1_hi = np.sqrt(2.0) * Mb * tb
        th1_hi = 0.5 * (x1_hi - np.arctan(x1_hi))
        # Since w_bar = sum_{j>=2} p_j w_j is an average of w_j <= X2_hi, w_bar <= min(2*(Sb/S2_lo)*tb^2, X2_hi)!
        if S2_lo > 1e-12:
            w_hi = np.minimum(2.0 * (Sb / S2_lo) * (tb ** 2), X2_hi)
        else:
            w_hi = X2_hi
        cs_hi = (S2_hi * (tb ** 2)) * np.sqrt(psi_hat(w_hi))
        Th_hi = th1_hi + cs_hi

        cos_lo = np.cos(np.minimum(Th_hi, 0.5 * np.pi))
        one_minus_cos_hi = 1.0 - cos_lo
        f1_lo = f1_min_interval(Ma * ta, Mb * tb)

        D_brack = (
            f1_lo * cos_lo
            + R1_lo * np.expm1(c2_lo * Sa * (ta ** 4)) * cos_lo
            - np.exp(-0.5 * (Ma ** 2) * (ta ** 2)) * one_minus_cos_hi
        )

        term_pos = np.where(
            D_brack >= 0,
            np.exp(-0.5 * S2_hi * (tb ** 2)) * D_brack / (tb ** 2),
            np.exp(-0.5 * S2_lo * (ta ** 2)) * D_brack / (ta ** 2),
        )

        X0 = np.maximum(np.minimum(2.0 * (Sb / max(S2_lo, 1e-9)) * (ta ** 2), np.maximum(X2_hi, 1e-5)), 1e-5)
        alpha = -2.0 * np.log(1.0 + X0) / X0 + 1.0 / (1.0 + X0)
        beta = ((1.0 + X0) * np.log(1.0 + X0) - X0) / ((X0 ** 2) * (1.0 + X0))
        Rrem_hi = np.exp(
            0.25 * (alpha * (2.0 * S2_lo * (ta ** 2)) + beta * (4.0 * Sb * (tb ** 4)))
        )
        if M2_hi > 1e-12:
            Rrem_hi = np.minimum(
                Rrem_hi, (1.0 + 2.0 * M2_hi * (ta ** 2)) ** (-S2_lo / (4.0 * M2_hi))
            )
        else:
            Rrem_hi = np.exp(-0.5 * S2_lo * (ta ** 2))
        R_hi = R1_hi * Rrem_hi
        term_neg = -(R_hi + np.exp(-0.5 * (ta ** 2))) / (ta ** 2)

        integrand_lo = np.where(Th_hi <= 0.5 * np.pi, term_pos, term_neg)
        main_int = np.sum(integrand_lo * dt_arr)

        # Exact Bernoulli-concavity tail bound on [T_max, infty):
        # For any c >= 0 and t >= T_max, put A = c * T_max^2 and theta = A / (1 + A) in [0, 1).
        # Concavity of w -> w^theta at w = 1 gives (t/T_max)^(2*theta) <= (1 + c*t^2)/(1 + c*T_max^2),
        # so (1 + c*t^2)^(-q) <= (1 + c*T_max^2)^(-q) * (t/T_max)^(-2*q*theta).
        A1 = 2.0 * (Ma ** 2) * (T_max ** 2)
        p1 = 0.5 * (A1 / (1.0 + A1))
        R1_T = (1.0 + A1) ** (-0.25)
        if M2_hi > 1e-12:
            A2 = 2.0 * M2_hi * (T_max ** 2)
            q2 = S2_lo / (4.0 * M2_hi)
            p2 = 2.0 * q2 * (A2 / (1.0 + A2))
            Rrem_T = (1.0 + A2) ** (-q2)
        else:
            # Exact Gaussian tail: exp(-0.5*S2_lo*t^2) <= exp(-0.5*S2_lo*T_max^2) * (t/T_max)^(-S2_lo*T_max^2)
            p2 = S2_lo * (T_max ** 2)
            Rrem_T = np.exp(-0.5 * S2_lo * (T_max ** 2))
        p_exp = p1 + p2
        tail_err = (R1_T * Rrem_T) / ((p_exp + 1.0) * T_max) + np.exp(
            -0.5 * T_max ** 2
        ) / (T_max ** 3)

        # Round down conservatively by 1e-11 for IEEE-754 rounding safety
        return (main_int + small_err - tail_err - 1e-11) / (Mb ** 4 + Sb)

    queue = []
    M_grid = np.linspace(0.10, 1.00, 37)
    for i in range(len(M_grid) - 1):
        Ma, Mb = M_grid[i], M_grid[i + 1]
        S4_upper = min(Mb ** 2, 1.0 - Ma ** 2) * (1.0 - Ma ** 2)
        queue.append((Ma, Mb, 0.0, S4_upper, 0))

    certified = 0
    min_ratio = 1e9
    failed = []
    while queue:
        Ma, Mb, Sa, Sb, depth = queue.pop()
        feas_S4_max = min(Mb ** 2, 1.0 - Ma ** 2) * (1.0 - Ma ** 2)
        if Sa > feas_S4_max + 1e-15:
            continue
        Sb = min(Sb, feas_S4_max)
        ratio = certify_box(Ma, Mb, Sa, Sb)
        if ratio > 1e-4:
            certified += 1
            if ratio < min_ratio:
                min_ratio = ratio
        elif depth < 8:
            Mm = 0.5 * (Ma + Mb)
            Sm = 0.5 * (Sa + Sb)
            queue.append((Ma, Mm, Sa, Sm, depth + 1))
            queue.append((Ma, Mm, Sm, Sb, depth + 1))
            queue.append((Mm, Mb, Sa, Sm, depth + 1))
            queue.append((Mm, Mb, Sm, Sb, depth + 1))
        else:
            failed.append((Ma, Mb, Sa, Sb, ratio))

    print(
        f"Certified boxes: {certified}, Failed boxes: {len(failed)}, "
        f"Min certified ratio (I/L4): {min_ratio:.6f}"
    )
    assert len(failed) == 0, f"Uncertified boxes remained: {failed[:5]}"


if __name__ == "__main__":
    run_certification()
