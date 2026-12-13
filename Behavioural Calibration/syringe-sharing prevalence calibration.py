import pandas as pd
import matplotlib.pyplot as plt

# Load data
file_path = file_path = r"lambda_s_sharing_rate_search.csv"
df = pd.read_csv(file_path)
df.columns = df.columns.str.strip()

# Sort
df_sorted = df.sort_values("best-fitness-rechecked")

# -------------------------

plt.rcParams.update({
    "figure.dpi": 400,
    "font.family": "serif",
    "font.size": 10,
    "axes.labelsize": 11,
    "xtick.labelsize": 9,
    "ytick.labelsize": 9,
    "axes.linewidth": 1.2,
    "lines.linewidth": 1.5,
    "xtick.major.width": 1.2,
    "ytick.major.width": 1.2,
})

# -------------------------
# Plot 1: Bar plot (grayscale)
# -------------------------
plt.figure()


plt.bar(
    df_sorted["search-number"].astype(str),
    df_sorted["best-fitness-rechecked"],
    color="black"
)

plt.xlabel("Evaluated parameter combination")
plt.ylabel("Calibration error")


plt.ylim(bottom=0)

# Clean axes
ax = plt.gca()
ax.spines["top"].set_visible(False)
ax.spines["right"].set_visible(False)

plt.tight_layout()
plt.savefig("calibration_error_bar.tiff", dpi=400)
plt.show()


# -------------------------
# Plot 2: Scatter (grayscale)
# -------------------------
plt.figure()

scatter = plt.scatter(
    df["lambda-s*"],
    df["p-share*"],
    c=df["best-fitness-rechecked"],
    cmap="gray_r",
    edgecolors="black",
    linewidths=0.5
)

plt.xlabel(r"$\lambda_s$")
plt.ylabel(r"$p_{\mathrm{share}}$")

cbar = plt.colorbar(scatter)
cbar.set_label("Calibration error", fontsize=10)


plt.xlim(df["lambda-s*"].min()*0.98, df["lambda-s*"].max()*1.02)
plt.ylim(df["p-share*"].min()*0.98, df["p-share*"].max()*1.02)

# Clean axes
ax = plt.gca()
ax.spines["top"].set_visible(False)
ax.spines["right"].set_visible(False)

plt.tight_layout()
plt.savefig("parameter_space_scatter.tiff", dpi=400)
plt.show()