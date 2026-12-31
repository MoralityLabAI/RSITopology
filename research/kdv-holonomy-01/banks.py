"""Descriptive read-only pilot. Run only on the two pinned dev archives."""
import os
for key in ("OPENBLAS_NUM_THREADS","OMP_NUM_THREADS","MKL_NUM_THREADS"):
    os.environ[key] = "1"

import argparse
import hashlib
import io
import json
from pathlib import Path
import numpy as np
from transport import FLOOR, lineage

FILES = {
    "nb43": ("nb43/nb43_full_train_dev_dev.npz",
             "9fb9c930a01ebce5471b2cb1238464d3466119ba2c4b083e5a72ee2a64c97a84",100,3072),
    "inky": ("inky_ndif/inky_ndif_full_dev.npz",
             "2496bbd30637d6a05a0944d1a66bd665e2bd7f74e022b4a5e2d3101eba498b24",32,2304),
}
GAP = .01


def read_bank(root, name):
    file,digest,count,width = FILES[name]
    p = (root/file).resolve()
    if (not p.is_relative_to(root.resolve()) or
            any(word in p.as_posix().lower() for word in
                ("confirm","sealed","holdout","reserve","blc17_72","gauge05_conf",
                 "bae04_inky_eval","positron02_conf","gimme_confirm","bae03_fresh_confirm"))):
        raise PermissionError("not an allowed development archive")
    data = p.read_bytes()
    if hashlib.sha256(data).hexdigest()!=digest:
        raise ValueError("bank digest mismatch")
    with np.load(io.BytesIO(data),allow_pickle=False) as z:
        H, idx, var = (z[k] for k in ("H_6","root_idx","variant_idx"))
    order = np.lexsort((var,idx))
    if not (H.shape==(4*count,6,width) and H.dtype==np.float16 and np.isfinite(H).all()
            and np.array_equal(idx[order],np.repeat(np.unique(idx),4))
            and np.array_equal(var[order],np.tile(np.arange(4),count))):
        raise ValueError("incomplete or unexpected bank")
    return H[order].astype(float).reshape(count,2,2,6,width).transpose(0,1,3,4,2)


def unit(x):
    l = np.linalg.norm(x,axis=-1,keepdims=True)
    if np.any(l<1e-14):
        raise ArithmeticError("undefined baseline direction")
    return x/l


def cross(A,B):
    """All B^T A in the Cartesian product of two lists of plane frames."""
    a, b = [x.transpose(0,2,1).reshape(-1,x.shape[1]) for x in (A,B)]
    return (a @ b.T).reshape(len(A),2,len(B),2).transpose(0,2,3,1)


def retain(M):
    return np.clip(np.linalg.svd(M,compute_uv=False)[...,-1]**2,0,1)


def jacobians(train, test):
    D = train.reshape(-1,train.shape[-1])
    D = D-D.mean(axis=0)
    val, V = np.linalg.eigh(D@D.T)
    if val[-16] <= 1e-12*val[-1]:
        raise ArithmeticError("insufficient PCA rank")
    W = D.T @ (V[:,-16:]/np.sqrt(val[-16:]))
    Z = train @ W
    for v in range(5):
        x,y = (Z[:,:,i,:].reshape(-1,16) for i in (v,v+1))
        x, y = x-x.mean(axis=0), y-y.mean(axis=0)
        gram = x.T@x
        J = np.linalg.solve(gram+.001*np.trace(gram)/16*np.eye(16),x.T@y)
        images = unit((test[:,:,v,:]@W)@J)
        yield (images[:,0] @ images[:,1].T)**2


def scores(values, mask):
    out = []
    for i in range(len(values)):
        if not mask[i,i]:
            continue
        other = mask[i].copy()
        other[i] = False
        if not other.any():
            continue
        x,y = values[i,i],values[i,other]
        out.append([i,float(x),float(y.mean()),float(np.mean((x>y)+.5*(x==y)))])
    return out


def summarize(rows, minimum=1):
    by_root = {}
    for i,*record in rows:
        by_root.setdefault(i,[]).append(record)
    n = len(by_root)
    if n < minimum:
        return dict(roots=n,root_visits=len(rows),status="unavailable")
    a,b,w = np.mean([np.mean(r,axis=0) for r in by_root.values()],axis=0)
    return dict(roots=n,root_visits=len(rows),paired=float(a),mismatched=float(b),
                win_fraction=float(w),status="descriptive")


def analyze(B):
    rng = np.random.default_rng(149035)
    contrast = B[...,1]-B[...,0]
    U, S, VT = np.linalg.svd(B,full_matrices=False)
    Q = U @ VT
    supported = (S[...,0]>0) & (S[...,1]>=GAP*S[...,0])
    visits = []
    all_scores = {key:[] for key in ("clock","PCA","fitted_Jacobian","retention","return")}
    gauge_max = reverse_max = 0.
    qr_error = 0.
    max_supported_min = None
    edge_hits = dict(A_time=0,context_next=0,B_time=0,context_now=0)
    passed = []
    for fold in (0,1):
        ids = np.arange(fold,len(B),2)
        A, C = Q[ids,0],Q[ids,1]
        P, R = unit(contrast[ids,0]),unit(contrast[ids,1])
        ok = supported[ids]
        horizontal = [cross(A[:,i],C[:,i]) for i in range(6)]
        axes = [(P[:,i] @ R[:,i].T)**2 for i in range(6)]
        for v, jac in enumerate(jacobians(contrast[1-fold::2],contrast[ids])):
            a = A[:,v+1].transpose(0,2,1)@A[:,v]
            b = C[:,v].transpose(0,2,1)@C[:,v+1]
            supports = ok[:,0,v:v+2].all(1)[:,None]&ok[:,1,v:v+2].all(1)[None,:]
            retain4 = np.minimum(np.minimum(retain(a)[:,None],retain(b)[None,:]),
                                 np.minimum(retain(horizontal[v]),retain(horizontal[v+1])))
            admit = supports & (retain4>=FLOOR)
            # Independent direct check of each supported true square. Avoid
            # cross(), the SVD frames and the batched Cartesian indexing.
            for i in np.flatnonzero(supports.diagonal()):
                raw = B[ids[i]]
                frames = np.linalg.qr(np.stack((raw[0,v],raw[0,v+1],raw[1,v+1],raw[1,v])))[0]
                checks = []
                for l,key in enumerate(edge_hits):
                    M = frames[(l+1)%4].T @ frames[l]
                    val = float(np.linalg.eigvalsh(M.T@M)[0])
                    checks.append(val)
                    edge_hits[key] += int(val >= FLOOR)
                qr_error = max(qr_error,abs(min(checks)-float(retain4[i,i])))
                if (min(checks)>=FLOOR) != admit[i,i] or qr_error>1e-10:
                    raise ArithmeticError("QR cross-check failed")
                if max_supported_min is None or min(checks)>max_supported_min:
                    max_supported_min = min(checks)
            # Only compose edges on admitted squares.
            result = np.zeros_like(retain4)
            for i,j in zip(*np.nonzero(admit)):
                square = np.stack((A[i,v],A[i,v+1],C[j,v+1],C[j,v]))
                r = lineage(square)
                if r["status"]!="admitted":
                    raise ArithmeticError("gate disagreement")
                result[i,j] = 1-r["loss"]/2
                if i==j:
                    H = r["H"]
                    G = np.linalg.qr(rng.normal(size=(4,2,2)))[0]
                    G[1,:,0] *= -1
                    hg = lineage(square@G)["H"]
                    hr = lineage(square[[0,3,2,1]])["H"]
                    gauge_max = max(gauge_max,float(np.linalg.norm(hg-G[0].T@H@G[0])))
                    reverse_max = max(reverse_max,float(np.linalg.norm(hr-H.T)))
                    passed.append(dict(visit=v,fold=fold,det=r["det_real"],D=r["loss"]/2))
            paired = np.eye(len(ids),dtype=bool)
            visits.append(dict(fold=fold,visit=v,pairs=len(ids),
                               supported=int(np.trace(supports)),admitted=int(np.trace(admit)),
                               mismatches=int((~paired).sum()),
                               mismatched_admitted=int((admit&~paired).sum()),
                               paired_median_retention=float(np.median(retain4.diagonal()))))
            for key,vals in [("PCA",(axes[v]+axes[v+1])/2),("clock",np.zeros_like(jac)),
                             ("fitted_Jacobian",jac),("retention",retain4),("return",result)]:
                mask = admit if key=="return" else (supports if key=="retention" else np.ones_like(admit))
                for i,*r in scores(vals,mask):
                    all_scores[key].append([int(ids[i]),*r])
    if max(gauge_max,reverse_max)>1e-9:
        raise ArithmeticError("basis or reversal control failed")
    totals = {k:sum(r[k] for r in visits) for k in
              ("pairs","supported","admitted","mismatches","mismatched_admitted")}
    return dict(roots=len(B),totals=totals,visits=visits,paired_returns=passed,
                qr_discrepancy=qr_error,edge_hits_supported=edge_hits,
                maximum_supported_minimum=max_supported_min,
                max_gauge_error=gauge_max if passed else None,
                max_reverse_error=reverse_max if passed else None,
                measures={k:summarize(v,20 if k=="return" else 1) for k,v in all_scores.items()})


if __name__=="__main__":
    p = argparse.ArgumentParser()
    p.add_argument("cache",type=Path)
    root = p.parse_args().cache
    out = {}
    for name,(file,digest,_,_) in FILES.items():
        result = analyze(read_bank(root,name))
        out[name] = dict(file=file,sha256=digest,**result)
        print(name, result["totals"], result["measures"])
    target = Path(__file__).parent/"receipts"/"banks.json"
    target.write_text(json.dumps(out,indent=2,allow_nan=False)+"\n",encoding="utf8")
