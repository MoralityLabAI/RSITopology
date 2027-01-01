"""Reproduce the figure from the half-mass searches and KP4 path perturbations."""
import json
from pathlib import Path
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

root = Path(__file__).resolve().parent
data = json.loads((root/"radii.json").read_text())
paths = json.loads((root/"unfold.json").read_text())
ink,blue,orange,teal,grey = "#172a42","#235a9f","#b64717","#15736b","#576378"
plt.rcParams.update({"text.color":ink,"axes.labelcolor":ink,"axes.spines.top":False,
    "axes.spines.right":False,"axes.edgecolor":"#b6bfca","xtick.color":grey,"ytick.color":grey,
    "font.size":10,"axes.titleweight":"bold","axes.titlelocation":"left","axes.titlepad":13})
fig, (a,b) = plt.subplots(1,2,figsize=(12,5.7),gridspec_kw={"width_ratios":[1.15,1]})
fig.subplots_adjust(left=.075,right=.975,top=.745,bottom=.17,wspace=.28)
fig.text(.045,.911,"One collision can have several curvature scales",fontsize=19,weight="bold")
fig.text(.045,.846,"Each radius encloses half of the local curvature mass. A steeper slope means a faster shrinking region.",
         color=grey,fontsize=11)
a.set_title("Six-pole KdV  /  same field and wave")
for i,col,mark,label in [(6,teal,"D","Second derivative   3"),
                         (0,blue,"o","Simple zero   2"),
                         (1,orange,"s","Double zero   1.5")]:
    rows = data[i]["rows"]
    x = np.array([-v["log10_s"] for v in rows])
    y = -np.log10([v["physical_radius"] for v in rows])
    a.plot(x,y,lw=2,c=col,marker=mark,ms=5,label=label)
a.legend(loc="upper left",frameon=False,fontsize=10)
a.set_xticks([6,12,18,24,30])
a.set_ylim(0,100)
a.set_xlabel("Separation scale   −log₁₀ s",labelpad=9)
a.set_ylabel("Half-mass radius   −log₁₀ R",labelpad=6)

b.set_title("Four-pole KP  /  changing the approach")
p = np.linspace(0,1,100)
b.plot(p,2-p/2,c=ink,lw=1.8,ls="--",label="Prediction   2 − p/2")
for sign,col,marker in [(-1,blue,"o"),(1,orange,"+")] :
    branch = [d for d in paths if d["branch"]==sign]
    b.scatter([.25,.5,.75],[d["slope"] for d in branch],s=115 if sign<0 else 60,
              facecolors="none" if sign<0 else col,color=col,linewidth=1.9,marker=marker,
              zorder=5,label="Left zero" if sign<0 else "Right zero")
b.text(.045,1.555,"The two fitted slopes agree\nwithin 0.000011 at every p.",color=grey,fontsize=10)
b.set_xlim(0,1)
b.set_ylim(1.47,2.03)
b.set_yticks([1.5,1.625,1.75,1.875,2])
b.set_xticks([0,.25,.5,.75,1])
b.set_xlabel(r"Transverse approach   $y=-s^{2+p}/2$",labelpad=9)
b.set_ylabel("Measured radius exponent",labelpad=6)
b.legend(loc="upper right",frameon=False,fontsize=9.5)
for ax in (a,b):
    ax.set_axisbelow(True)
    ax.grid(color="#e1e7ec",lw=.8)
fig.savefig(root/"scales.png",dpi=150)
