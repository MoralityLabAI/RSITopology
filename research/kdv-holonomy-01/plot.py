"""Plot existing receipts without rerunning timings."""
import json
from pathlib import Path
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

root = Path(__file__).resolve().parent
def read(key):
    return json.loads((root/"receipts"/(key+".json")).read_text())

c, p = read("convergence"),read("precision")
cost = read("timings")["rows"]
colors = {"centered":"#b64a16","fourier":"#126f73","polar":"#483bac"}
labels = {"centered":"Centered difference","fourier":"Fourier","polar":"Polar product"}
plt.rcParams.update({"font.size":10,"axes.spines.top":False,"axes.spines.right":False,
                     "axes.labelcolor":"#263a50","axes.titleweight":"bold","axes.titlepad":10,
                     "axes.edgecolor":"#9caaba","text.color":"#13283f","legend.frameon":False})
fig, axes = plt.subplots(2,2,figsize=(11,7.6))
fig.subplots_adjust(top=.80,bottom=.095,left=.09,right=.97,wspace=.28,hspace=.52)
fig.text(.05,.937,"Transport on rational wave jets",weight="bold",size=18)
fig.text(.05,.894,"Chord error measures distance on the unit circle. Only admitted grids enter the method comparison.",size=11)
for ax,name,title in zip(axes.flat[:3],["kp","cubic_close","kp"],
    ["Transverse KP  ·  s = 1","Cubic KdV near collision  ·  s = 0.001","KP at measured CPU cost"]):
    for i,(method,color) in enumerate(colors.items()):
        rows = [d for d in c[name]["grid"] if d["status"]=="admitted"]
        x = [d["nodes"] for d in rows]
        if ax is axes[1,0]:
            x = [next(r["total_us"] for r in cost if r["case"]==name and r["method"]==method
                      and r["nodes"]==n)/1000 for n in x]
        ax.loglog(x,[max(d["error"][method],1e-16) for d in rows],
                  marker=["o","s","^"][i],ms=4,color=color,lw=1.7,label=labels[method])
    ax.set_title(title,loc="left")
    ax.set_xlabel("Median milliseconds, including gates" if ax is axes[1,0] else "Contour samples")
    ax.set_ylabel("Chord error")
    ax.set_ylim(5e-17,1)
    ax.set_yticks([1e-16,1e-12,1e-8,1e-4,1])
ax = axes[1,1]
ax.semilogy([d["digits"] for d in p["unprotected"]],[d["spurious_chord"] for d in p["unprotected"]],
            color="#a82c59",marker="o",ms=5,lw=2)
ax.set_title("False return on an exact KP retrace",loc="left")
ax.set_xlabel("Decimal working digits")
ax.set_ylabel("Distance from identity")
ax.set_yticks([1,1e-10,1e-20,1e-30,1e-40])
ax.annotate("0.52 at 15 digits",xy=(15,.52),xytext=(26,1e-4),arrowprops=dict(arrowstyle="->"))
for ax in axes.flat:
    ax.grid(color="#dce3e9",linewidth=.7)
    ax.set_axisbelow(True)
fig.legend(*axes[0,0].get_legend_handles_labels(),loc="upper right",bbox_to_anchor=(.98,.984),ncol=3,
           columnspacing=1.3,handlelength=1.8)
fig.savefig(root/"convergence.png",dpi=155)
