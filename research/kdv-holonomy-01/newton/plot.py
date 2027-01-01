"""Recreate the hierarchy and convergence graphic from both receipts."""
from pathlib import Path
from fractions import Fraction
import json
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

ROOT = Path(__file__).resolve().parent
runs = json.loads((ROOT/"measurements.json").read_text())
cases = json.loads((ROOT/"predictions.json").read_text())["cases"]
ink, teal, gold, rose, pale = "#122C46", "#00776D", "#AA560B", "#AF365D", "#DEE6E9"
plt.rcParams.update({"font.family":"DejaVu Sans", "text.color":ink, "axes.labelcolor":ink,
                     "xtick.color":ink, "ytick.color":ink, "axes.edgecolor":pale,
                     "axes.spines.top":False, "axes.spines.right":False, "font.size":10})
fig = plt.figure(figsize=(12,7.2),facecolor="white")
fig.text(.065,.932,"A single KP collision resolves into three curvature scales",
         fontsize=19, weight="bold")
fig.text(.066,.888,r"First jet of the partner wave  •  $t=s^3/12$,  $y=s^p$  •  flux measured in turns ($2\pi$)",
         fontsize=11)
ax = fig.add_axes([.066,.577,.89,.25])
ax.axis("off")
ax.set_xlim(-.03,1.07)
ax.set_ylim(-.05,1.12)
ax.text(0,1.01,r"Branching at $p=17/8$",fontsize=13,weight="bold")
def line(x1,y1,x2,y2):
    ax.plot([x1,x2],[y1,y2],lw=2,color="#AAC0CC",zorder=1)
def point(x,y,c=ink,fill=True):
    ax.scatter(x,y, s=110 if fill else 48, edgecolors=c,
               color=c if fill else "white",linewidths=1.7,zorder=3)
line(.02,.42,.34,.42)
point(.02,.42,ink,False)
ax.text(.02,.17,"8 incoming",ha="left")
point(.17,.42,teal)
ax.text(.17,.62,r"$s^{17/24}$  •  3 turns",color=teal,weight="bold",ha="center",fontsize=11)
ax.text(.25,.17,"5 pass inward",ha="center")
point(.34,.42,ink,False)
line(.34,.42,.43,.74)
line(.43,.74,.60,.74)
line(.34,.42,.43,.1)
line(.43,.1,.76,.1)
point(.47,.74,ink,False)
point(.60,.74,gold)
ax.text(.64,.69,r"$s^{11/8}$  •  1 turn",color=gold,weight="bold",fontsize=11)
for x in np.linspace(.43,.70,6):
    point(x,.10,ink,False)
point(.76,.1,rose)
ax.text(.79,.05,r"$s^{17/8}$  •  4 × 1 turn",color=rose,weight="bold",fontsize=11)
ax.text(.59,.28,"Six terms locate each inner center",ha="center",fontsize=10)
ax.text(1.05,1.01,"Open circles pass flux onward",fontsize=9,ha="right",color="#526A81")

left = fig.add_axes([.08,.12,.385,.355])
right = fig.add_axes([.568,.12,.385,.355])
for ax in [left,right]:
    ax.grid(axis="y",lw=.7,color=pale)
    ax.set_axisbelow(True)
    ax.tick_params(length=0,pad=6)
left.set_title("Scale exponents for paths with $p>2$",loc="left",weight="bold",pad=14,fontsize=13)
left.plot([2,2.25,4],[2/3,.75,.75],color=teal,lw=2)
left.plot([2,2.25],[2,.75],color=gold,lw=2)
left.plot([2,4],[2,4],color=rose,lw=2)
left.axvline(2.25,color="#839BAD",ls=":",lw=1)
for name,row in cases.items():
    if name.startswith("nested_"):
        p = float(Fraction(name[7:].replace("_","/")))
        for exp,charges in row["spectrum"].items():
            color = rose if len(charges)>1 else gold if charges==[1] else teal
            left.scatter(p,float(Fraction(exp)),color=color,s=40,edgecolors="white",zorder=3)
left.set(xlim=(1.96,4.05),ylim=(.35,4.2),xticks=[2,2.25,2.5,3,3.5,4],yticks=[.75,1.5,2,3,4],
         xlabel=r"Path exponent $p$",ylabel=r"Radius exponent $\lambda$ in $s^\lambda$")
left.text(2.33,3.78,"Four inner turns",color=rose)
left.text(2.79,.97,"Four outer turns",color=teal)
left.annotate("One branch merges",xy=(2.15,1.25),xytext=(2.5,1.9),
              color=gold,arrowprops=dict(arrowstyle="->",color=gold))
right.set_title("A missing center term loses the peak",loc="left",weight="bold",pad=14,fontsize=13)
X,Y,Z = [],[],[]
for run in runs:
    if run["name"]=="nested_17_8":
        node = next(n for n in run["nodes"].values() if n["level"]=="17/8")
        X.append(run["k"])
        Y.append(node["probes"][0]["measured"][1])
        Z.append(node["probes"][0]["truncated"])
right.plot(X,Y,color=rose,marker="o",lw=2)
right.plot(X,Z,color=ink,marker="s",lw=1.5,ls="--",ms=5)
right.text(214,.439,"All six terms",color=rose)
right.text(214,.045,"First five terms",color=ink)
right.set(xlim=(18,396), ylim=(-.04,.57),xticks=X,yticks=[0,.1,.2,.3,.4,.5],
          xlabel=r"Collision parameter $k$ in $s=10^{-k}$",ylabel="Flux in the predicted half-flux disk")
right.text(34,.524,"Target  0.5",fontsize=9)
fig.savefig(ROOT/"hierarchy.png",dpi=155)
