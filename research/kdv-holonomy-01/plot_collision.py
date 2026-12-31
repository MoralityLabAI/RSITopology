"""Make the two-scale comparison from recorded quadrature and analytic divisors."""
import json
from pathlib import Path
import matplotlib
matplotlib.use("Agg")
from matplotlib import pyplot as plt
from matplotlib.patches import Circle
import numpy as np

root = Path(__file__).resolve().parent
data = json.loads((root/"receipts"/"collision.json").read_text())
ink, blue, red, grid = "#13283f","#2363a2","#b13f25","#dce3e9"
plt.rcParams.update({"font.size":10,"text.color":ink,"axes.edgecolor":"#9fafbc",
                     "axes.labelcolor":ink,"axes.spines.top":False,"axes.spines.right":False})
fig = plt.figure(figsize=(11.2,7.2))
gs = fig.add_gridspec(2,2,left=.075,right=.975,top=.81,bottom=.105,wspace=.25,
                      hspace=.42,width_ratios=(1,2.05))
fig.text(.05,.929,"Where the projected rotation survives",fontsize=19,weight="bold")
for i,(m,label,name) in enumerate(((3,"Cubic KdV","cubic"),(2,"Transverse KP","kp"))):
    ax = fig.add_subplot(gs[i,0])
    poles = np.exp(2j*np.pi*np.arange(m)/m)
    z = np.exp(1j*np.pi*(2*np.arange(m)+1)/m)/(m-1)**(1/m)
    ax.set_aspect("equal")
    ax.set_xlim(-1.5,1.55)
    ax.set_ylim(-1.28,1.28)
    ax.axvline(0,c=grid,lw=.8)
    ax.axhline(0,c=grid,lw=.8)
    ax.add_patch(Circle((1,0),.35,facecolor="#e1edfb",edgecolor=blue,linewidth=1.3))
    ax.scatter(poles.real,poles.imag,c=blue,marker="x",s=55,lw=2,label="Field poles",zorder=3)
    ax.scatter(z.real,z.imag,s=55,facecolor="white",edgecolor=red,lw=2,
               label="Zoom centers in the limit",zorder=4)
    ax.set_xticks([-1,0,1])
    ax.set_yticks([-1,0,1])
    ax.set_title(label+"   /   scaled plane",fontsize=11,loc="left",weight="bold",pad=8)
    ax.set_ylabel("Im Z")
    ax.set_xlabel("Re Z",labelpad=0)
    if i==0:
        ax.legend(loc="lower left",bbox_to_anchor=(-.1,1.19),frameon=False,ncol=2,fontsize=9,
                  handletextpad=.3,columnspacing=.7,borderaxespad=0)
    ax = fig.add_subplot(gs[i,1])
    circles = data["pole_circles"][name]
    k = np.array(list(map(int,circles)))
    p = np.abs([float(circles[str(t)]["phase"]) for t in k])
    vals = [[abs(float(r["reference"])) for r in data["rows"] if r["m"]==m and
             r["scale_exponent"]==t] for t in k]
    ax.semilogy(k,np.degrees(p),"o-",c=blue,lw=2,ms=4,label="Around one pole")
    ax.semilogy(k,np.degrees(np.max(vals,axis=1)),"o-",c=red,lw=2,ms=4,
                label="Largest zoom phase across sheets")
    ax.set_ylabel("Phase magnitude (degrees)")
    ax.set_xticks(k,labels=[r"$10^{-"+str(t)+"}$" for t in k])
    ax.set_ylim(1e-24,1e4)
    ax.set_yticks([1e-22,1e-16,1e-10,1e-4,1e2])
    ax.grid(color=grid,lw=.7)
    ax.set_axisbelow(True)
    ax.text(12,3,"72° limit",color=red,ha="right",va="top",weight="bold")
    ax.set_xlabel("Pole scale s",labelpad=0)
    ax.set_title(label+"   /   projected phase",fontsize=11,loc="left",weight="bold",pad=8)
    if i==0:
        ax.legend(loc="lower left",bbox_to_anchor=(-.01,1.19),frameon=False,ncol=2,fontsize=9,
                  borderaxespad=0)
fig.savefig(root/"collision.png",dpi=145)
