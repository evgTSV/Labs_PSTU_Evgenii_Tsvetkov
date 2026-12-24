"""Графики к ЛР 12, вариант 25: x - 2 + sin(1/x) = 0 на [1; 2].

Итерации берутся из вывода программы (report/console.txt), чтобы графики
показывали именно то, что посчитала программа на C++.
Запуск: python3 plots.py  ->  ../out/img/plot_*.svg
"""
import math
import re
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

HERE = Path(__file__).resolve().parent
OUT = HERE.parent / "out" / "img"
CONSOLE = HERE.parent / "console.txt"

plt.rcParams.update({
    "font.family": "serif",
    "font.serif": ["Times New Roman", "Liberation Serif"],
    "mathtext.fontset": "stix",
    "font.size": 12,
    "axes.labelsize": 13,
    "legend.fontsize": 11,
    "axes.linewidth": 0.8,
    "xtick.direction": "in",
    "ytick.direction": "in",
    "xtick.top": True,
    "ytick.right": True,
    "svg.fonttype": "path",
    "axes.formatter.use_locale": False,
})

BLUE, ORANGE, GREEN, RED, GREY = "#1f5fa8", "#d9730d", "#2e8b57", "#c0392b", "#555555"
ROOT_EXACT = 1.3077
W = 6.5  # ширина рисунка, дюймы (~165 мм — ширина текста)


def F(x):
    return x - 2 + np.sin(1 / x)


def dF(x):
    return 1 - np.cos(1 / x) / x ** 2


def phi(x):
    return 2 - np.sin(1 / x)


def read_runs():
    """Последовательности x_n трёх методов из вывода программы."""
    runs, cur = {}, None
    for line in CONSOLE.read_text().splitlines():
        if line.startswith("Iteration method"):
            cur = runs.setdefault("iter", [])
        elif line.startswith("Newton's method"):
            cur = runs.setdefault("newton", [])
        elif line.startswith("Bisection method"):
            cur = runs.setdefault("bisect", [])
        elif cur is not None and re.fullmatch(r"\s*\d+\s+-?\d+\.\d+", line):
            cur.append(float(line.split()[1]))
        elif cur is not None and ": x = " in line:
            cur = None
    return runs


def run_iter(x0, eps=1e-4):
    prev, x = x0, phi(x0)
    xs = [x]
    while abs(x - prev) >= eps:
        prev, x = x, phi(x)
        xs.append(x)
    return xs


def run_newton(x0, eps=1e-4):
    prev, x = x0, x0 - F(x0) / dF(x0)
    xs = [x]
    while abs(x - prev) >= eps:
        prev, x = x, x - F(x) / dF(x)
        xs.append(x)
    return xs


def run_bisect(a, b, eps=1e-4):
    cs = []
    while b - a >= eps:
        c = (a + b) / 2
        cs.append(c)
        if F(a) * F(c) <= 0:
            b = c
        else:
            a = c
    return cs


def precise_root():
    a, b = 1.0, 2.0
    for _ in range(80):
        c = (a + b) / 2
        if F(a) * F(c) <= 0:
            b = c
        else:
            a = c
    return (a + b) / 2


def comma(ax, fmt=None):
    """Десятичная запятая на осях."""
    def f(v, _pos, fmt=fmt):
        txt = (fmt or "{:g}").format(v)
        return "$" + txt.replace("-", "\u2212").replace(".", "{,}") + "$"
    ax.xaxis.set_major_formatter(matplotlib.ticker.FuncFormatter(f))
    ax.yaxis.set_major_formatter(matplotlib.ticker.FuncFormatter(f))


def grid_axes(ax):
    ax.grid(True, which="major", color="#d0d0d0", lw=0.6)
    ax.grid(True, which="minor", color="#ececec", lw=0.4)
    ax.minorticks_on()


def save(fig, name):
    for a in fig.axes:
        if a.get_yscale() == "linear":
            comma(a)
        else:
            a.xaxis.set_major_formatter(matplotlib.ticker.FuncFormatter(lambda v, _p: f"${v:g}$"))
    fig.savefig(OUT / f"{name}.svg", bbox_inches="tight", pad_inches=0.04)
    plt.close(fig)
    print("saved", OUT / f"{name}.svg")


def plot_function(root):
    fig, ax = plt.subplots(figsize=(W, 3.9))
    x = np.linspace(0.5, 2.5, 600)
    ax.axvspan(1, 2, color="#e8f0fa", zorder=0, label="Отрезок $[1;\\,2]$")
    ax.axhline(0, color="black", lw=0.8)
    ax.plot(x, F(x), color=BLUE, lw=2, label="$F(x)=x-2+\\sin(1/x)$")
    ax.plot([1, 2], [F(1), F(2)], "o", ms=6, color=BLUE, mfc="white", mew=1.5)
    ax.annotate(f"$F(1)={F(1):.4f}$".replace(".", "{,}").replace("-", "\u2212"), (1, F(1)), xytext=(1.03, -0.55), fontsize=11,
                arrowprops=dict(arrowstyle="-", color=GREY, lw=0.7))
    ax.annotate(f"$F(2)={F(2):.4f}$".replace(".", "{,}"), (2, F(2)), xytext=(1.62, 0.62), fontsize=11,
                arrowprops=dict(arrowstyle="-", color=GREY, lw=0.7))
    ax.plot(root, 0, "o", ms=8, color=RED, zorder=5, label=f"Корень $x^*\\approx{root:.4f}$".replace(".", "{,}"))
    ax.set_xlim(0.5, 2.5)
    ax.set_ylim(-1.0, 1.0)
    ax.set_xlabel("$x$")
    ax.set_ylabel("$F(x)$")
    grid_axes(ax)
    ax.legend(loc="upper left", framealpha=0.95)
    save(fig, "plot_function")


def plot_iterations(xs, x0, root):
    fig, (ax, bx) = plt.subplots(1, 2, figsize=(W, 4.1), gridspec_kw={"width_ratios": [1.35, 1]})
    # слева — вся картина «лестницы», справа — увеличенный фрагмент у корня
    for axis, lo, hi in ((ax, 1.0, 2.0), (bx, 1.30, 1.40)):
        t = np.linspace(lo, hi, 400)
        axis.plot(t, phi(t), color=BLUE, lw=2, label="$y=\\varphi(x)=2-\\sin(1/x)$")
        axis.plot(t, t, color=GREY, lw=1.2, ls="--", label="$y=x$")
        pts = [x0] + xs
        sx, sy = [pts[0]], [lo if axis is ax else pts[0]]
        for a, b in zip(pts, pts[1:]):
            sx += [a, b]
            sy += [b, b]
        axis.plot(sx, sy, color=ORANGE, lw=1.1, zorder=3, label="Итерации $x_{n}=\\varphi(x_{n-1})$")
        axis.plot(pts, [phi(p) for p in pts], "o", ms=4, color=ORANGE, zorder=4)
        axis.plot(root, root, "o", ms=7, color=RED, zorder=5)
        axis.set_xlim(lo, hi)
        axis.set_ylim(lo, hi)
        axis.set_aspect("equal")
        axis.set_xlabel("$x$")
        grid_axes(axis)
    ax.set_ylabel("$y$")
    for n, p in enumerate([x0] + xs[:1]):
        ax.annotate(f"$x_{n}$", (p, 1.0), xytext=(p + 0.012, 1.03), fontsize=11, color=ORANGE)
    ax.add_patch(plt.Rectangle((1.30, 1.30), 0.10, 0.10, fill=False, ec="black", lw=0.8))
    ax.legend(loc="upper left", framealpha=0.95, fontsize=9.5)
    bx.set_title("фрагмент $[1{,}30;\\,1{,}40]$", fontsize=11)
    bx.xaxis.set_major_locator(matplotlib.ticker.MultipleLocator(0.05))
    bx.yaxis.set_major_locator(matplotlib.ticker.MultipleLocator(0.05))
    fig.tight_layout(w_pad=1.2)
    save(fig, "plot_iterations")


def plot_newton(xs, x0, root):
    fig, (ax, bx) = plt.subplots(1, 2, figsize=(W, 4.1), gridspec_kw={"width_ratios": [1.35, 1]})
    pts = [x0] + xs
    for axis, lo, hi, ylo, yhi in ((ax, 1.0, 2.05, -0.25, 0.55), (bx, 1.29, 1.40, -0.02, 0.10)):
        t = np.linspace(lo, hi, 400)
        axis.axhline(0, color="black", lw=0.8)
        axis.plot(t, F(t), color=BLUE, lw=2, label="$y=F(x)$")
        for k, (a, b) in enumerate(zip(pts, pts[1:])):
            axis.plot([a, b], [F(a), 0], color=GREEN, lw=1.2, label="Касательные" if k == 0 else None)
            axis.plot([a, a], [0, F(a)], color=GREY, lw=0.8, ls=":")
            axis.plot(a, F(a), "o", ms=4.5, color=GREEN, zorder=4)
        axis.plot(root, 0, "o", ms=7, color=RED, zorder=5)
        axis.set_xlim(lo, hi)
        axis.set_ylim(ylo, yhi)
        axis.set_xlabel("$x$")
        grid_axes(axis)
    ax.set_ylabel("$F(x)$")
    for n, p in enumerate(pts[:2]):
        ax.annotate(f"$x_{n}$", (p, 0), xytext=(p + 0.01, -0.07), fontsize=11, color=GREEN)
    ax.add_patch(plt.Rectangle((1.29, -0.02), 0.11, 0.12, fill=False, ec="black", lw=0.8))
    ax.legend(loc="upper left", framealpha=0.95)
    bx.set_title("фрагмент у корня", fontsize=11)
    bx.xaxis.set_major_locator(matplotlib.ticker.MultipleLocator(0.05))
    fig.tight_layout(w_pad=1.2)
    save(fig, "plot_newton")


def plot_bisection(cs, root):
    """Отрезки [a_k; b_k] после каждого деления."""
    a, b = 1.0, 2.0
    segs = [(a, b)]
    for c in cs:
        if F(a) * F(c) <= 0:
            b = c
        else:
            a = c
        segs.append((a, b))
    n = len(segs)
    fig = plt.figure(figsize=(W, 6.2))
    gs = fig.add_gridspec(2, 2, height_ratios=[1, 1.35], width_ratios=[1, 1])
    ax = fig.add_subplot(gs[0, :])
    t = np.linspace(1, 2, 400)
    ax.axhline(0, color="black", lw=0.8)
    ax.plot(t, F(t), color=BLUE, lw=2, label="$y=F(x)$")
    for k, c in enumerate(cs[:4]):
        ax.axvline(c, color=ORANGE, lw=0.9, ls="--", label="Середины отрезков $c_k$" if k == 0 else None)
        ax.plot(c, F(c), "o", ms=5, color=ORANGE, zorder=4)
        ax.annotate(f"$c_{k + 1}$", (c, 0), xytext=(c + 0.006, 0.46),
                    fontsize=11, color=ORANGE)
    ax.plot(root, 0, "o", ms=7, color=RED, zorder=5)
    ax.set_xlim(1, 2)
    ax.set_ylim(-0.25, 0.55)
    ax.set_xlabel("$x$")
    ax.set_ylabel("$F(x)$")
    ax.legend(loc="lower right", framealpha=0.95)
    grid_axes(ax)

    def bars(axis, ks):
        for k in ks:
            sa, sb = segs[k]
            axis.plot([sa, sb], [k, k], color=BLUE, lw=3.2, solid_capstyle="butt")
            axis.plot([sa, sb], [k, k], "|", color=BLUE, ms=8, mew=1.3)
        axis.axvline(root, color=RED, lw=1, ls="--")
        axis.set_ylim(max(ks) + 0.6, min(ks) - 0.6)
        axis.set_yticks(list(ks))
        axis.set_xlabel("$x$")
        axis.grid(True, axis="x", color="#d0d0d0", lw=0.6)

    bx = fig.add_subplot(gs[1, 0])
    bars(bx, range(0, 7))
    bx.set_xlim(1, 2)
    bx.set_ylabel("Номер шага $k$")
    bx.set_title("отрезки $[a_k;\\,b_k]$, шаги 0–6", fontsize=11)
    bx.xaxis.set_major_locator(matplotlib.ticker.MultipleLocator(0.25))
    cx = fig.add_subplot(gs[1, 1])
    bars(cx, range(7, n))
    pad = (segs[7][1] - segs[7][0]) * 0.05
    cx.set_xlim(segs[7][0] - pad, segs[7][1] + pad)
    cx.set_title("шаги 7–14, увеличено", fontsize=11)
    cx.xaxis.set_major_locator(matplotlib.ticker.MultipleLocator(0.002))
    cx.plot([], [], color=RED, lw=1, ls="--", label=f"$x^*\\approx{root:.4f}$".replace(".", "{,}"))
    cx.legend(loc="lower left", framealpha=0.95, fontsize=10)
    fig.tight_layout(h_pad=1.0)
    save(fig, "plot_bisection")


def plot_convergence(runs, root):
    fig, ax = plt.subplots(figsize=(W, 3.9))
    style = {"iter": ("Метод итераций", ORANGE, "o"),
             "newton": ("Метод Ньютона", GREEN, "s"),
             "bisect": ("Метод половинного деления", BLUE, "^")}
    for key, xs in runs.items():
        name, col, mk = style[key]
        err = [max(abs(x - root), 1e-16) for x in xs]
        ax.semilogy(range(1, len(xs) + 1), err, marker=mk, color=col, lw=1.4, ms=6, label=name)
    ax.axhline(1e-4, color=RED, lw=1, ls="--", label="$\\varepsilon=10^{-4}$")
    ax.set_xlabel("Номер шага $n$")
    ax.set_ylabel("$|x_n-x^*|$")
    ax.set_xlim(0.5, max(len(v) for v in runs.values()) + 0.5)
    ax.xaxis.set_major_locator(matplotlib.ticker.MultipleLocator(1))
    ax.set_ylim(1e-14, 1)
    ax.grid(True, which="major", color="#d0d0d0", lw=0.6)
    ax.grid(True, which="minor", axis="y", color="#f0f0f0", lw=0.4)
    ax.legend(loc="lower right", framealpha=0.95)
    save(fig, "plot_convergence")


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    printed = read_runs()
    runs = {"iter": run_iter(1.5), "newton": run_newton(2.0), "bisect": run_bisect(1.0, 2.0)}
    for k in runs:  # полные значения совпадают с выводом программы (6 знаков)
        assert len(runs[k]) == len(printed[k]), k
        assert all(abs(p - q) < 6e-7 for p, q in zip(runs[k], printed[k])), k
    root = precise_root()
    print("root =", root, {k: len(v) for k, v in runs.items()})
    plot_function(root)
    plot_iterations(runs["iter"], 1.5, root)
    plot_newton(runs["newton"], 2.0, root)
    plot_bisection(runs["bisect"], root)
    plot_convergence(runs, root)


if __name__ == "__main__":
    main()
