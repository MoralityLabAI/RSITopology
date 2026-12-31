"""Generate CPU-only experiment receipts. Optional parity with two pinned modules."""
import os
for key in ("OPENBLAS_NUM_THREADS","MKL_NUM_THREADS","OMP_NUM_THREADS"):
    os.environ[key] = "1"

import argparse
from dataclasses import asdict, replace
import hashlib
import json
from pathlib import Path
import platform
import subprocess
import sys
import timeit
import types

import numpy as np
from mpmath import mp
from continuation import wave_tests
from transport import (Circle, FLOOR, TAU, distance, fine, lineage, phase, realify,
                       reference)

ROOT = Path(__file__).resolve().parent
OUT = ROOT/"receipts"
PIN = "1490351216907dcced264e1ab088b263fe8ff270"
BLOBS = {"holonomy":"c8c4c759ff03b2de040fc183321738a5c299bd94",
         "bifiltration":"52dd04646b1edbcf371f623bd3f551c9f4093ae6"}
CASES = {
    "centered_pole": Circle("stationary",center="0",radius=".5"),
    "offset_pole": Circle("stationary",center=".65",radius=".8"),
    "no_pole_inside": Circle("stationary",center="1.25",radius=".5"),
    "cubic": Circle("cubic"),
    "kp": Circle("kp"),
    "cubic_close": Circle("cubic","0.001"),
    "kp_close": Circle("kp","0.001"),
}
METHODS = ("centered","fourier","polar")


def save(file, data):
    OUT.mkdir(exist_ok=True)
    (OUT/file).write_text(json.dumps(data,indent=2,allow_nan=False)+"\n", encoding="utf8")


def load_pinned(repo, name):
    spec = PIN+":rsi_topology/"+name+".py"
    source = subprocess.check_output(["git","-C",str(repo),"cat-file","blob",spec])
    digest = hashlib.sha1(b"blob %d\0"%len(source)+source).hexdigest()
    if digest != BLOBS[name]:
        raise ValueError("pin mismatch")
    mod = types.ModuleType("pinned_"+name)
    sys.modules[mod.__name__] = mod
    exec(compile(source, spec,"exec"),mod.__dict__)
    return mod


def matched_cycles():
    # Both cycles have distinct sampled vertices (127 odd).
    c = CASES["centered_pole"]
    K = 127
    p = .2
    rho = p*(1-p)*(np.sin(np.pi/K)/np.sin(2*np.pi/K))**2
    q = (1-np.sqrt(1-4*rho))/2
    one = c.frames(K)
    two = replace(c,radius=str(np.sqrt(q/(1-q)))).frames(K)[2*np.arange(K)%K]
    return one,two,float(q)


def pinned_parity(repo):
    hol, graph = [load_pinned(repo,k) for k in BLOBS]
    rows = {}
    for name, circle in CASES.items():
        for count in (8,128):
            B = realify(circle.frames(count))
            local = lineage(B)
            ids = list(map(str,range(count)))
            edges = []
            for i, node in enumerate(ids):
                _, sigma = hol.procrustes_transport(B[i-1],B[i])
                edges.append(graph.BifiltrationEdge(node,ids[i-1],node,
                                                    float(min(sigma)**2)))
            gate = graph.build_lineage_holonomy_bifiltration(
                edges=edges, lineage_floor=FLOOR, registered_nodes=ids,
                loops=[graph.BifiltrationLoop("contour",tuple(ids))])
            entry = gate.attestation_metadata()
            entry["local"] = local["status"]
            if bool(gate.admitted_loop_ids) != (local["status"]=="admitted"):
                raise AssertionError(entry)
            if gate.admitted_loop_ids:
                result = hol.loop_holonomy(B)
                entry.update(matrix_error=float(np.linalg.norm(result.matrix-local["H"],2)),
                             retention_error=abs(result.minimum_edge_worst_direction_retention-local["retention"]),
                             canonical_degrees=list(hol.canonical_rotation_angles_degrees(result.matrix)))
                if max(entry["matrix_error"],entry["retention_error"])>1e-10:
                    raise AssertionError(entry)
            rows[f"{name}/{count}"] = entry
    one,two,q = matched_cycles()
    ids = list(map(str,range(len(one))))
    evidence, spectra = [], []
    for arm in (one,two):
        B = realify(arm)
        sigmas = [hol.procrustes_transport(B[i-1],v)[1] for i,v in enumerate(B)]
        edges = [graph.BifiltrationEdge(node,ids[i-1],node,float(min(sigmas[i])**2))
                 for i,node in enumerate(ids)]
        gate = graph.build_lineage_holonomy_bifiltration(
            edges=edges,lineage_floor=FLOOR,registered_nodes=ids,
            loops=[graph.BifiltrationLoop("matched",tuple(ids))])
        if not gate.admitted_loop_ids:
            raise AssertionError("incomplete matched cycle")
        result = hol.loop_holonomy(B)
        spectra.append(np.array(result.edge_squared_singular_values))
        evidence.append(dict(beta_1=gate.beta_1,retention=result.minimum_edge_worst_direction_retention,
                             canonical_degrees=hol.canonical_rotation_angles_degrees(result.matrix)[0],
                             identity_loss=result.identity_loss))
    matched = dict(q=q,nodes=len(ids),arms=evidence,
                   max_ordered_retention_delta=float(np.max(abs(spectra[0]-spectra[1]))))
    return dict(commit=PIN, git_blobs=BLOBS, comparisons=rows,matched=matched)


def brief(data):
    return {k:v for k,v in data.items() if k!="H"}


def controls():
    c = CASES["centered_pole"]
    N = 128
    n = c.frames(N)
    walk = n[np.minimum(np.arange(N),N-np.arange(N))]
    B = realify(n)
    F = lineage(B)
    rng = np.random.default_rng(149035)
    G = np.linalg.qr(rng.normal(size=(N,2,2)))[0]
    G[::3,:,0] *= -1
    gauged = lineage(B@G)
    reverse = lineage(B[np.arange(N)*-1])
    flat = lineage(np.tile(B[:1],(N,1,1))@G)
    def retain(v):
        return abs((np.roll(v,-1,axis=0).conj()*v).sum(axis=1))**2
    noise = n*np.exp(1j*rng.uniform(0,TAU,(N,1)))
    one,two,q = matched_cycles()
    double = dict(nodes=len(one),q=q,ordered_retention_delta=float(max(abs(retain(one)-retain(two)))),
                  once=brief(lineage(realify(one))),twice=brief(lineage(realify(two))))
    return dict(circle=brief(F), retrace=brief(lineage(realify(walk))), two_cycles=double,
                matched_retention_error=float(max(abs(retain(n)-retain(walk)))),
                constant_plane=brief(flat),
                reversal_error=float(np.linalg.norm(reverse["H"]-F["H"].T)),
                orthogonal_gauge_error=float(np.linalg.norm(gauged["H"]-G[0].T@F["H"]@G[0])),
                periodic_random_gauge_chord={m:distance(phase(n,m),phase(noise,m)) for m in METHODS},
                same_winding=[dict(radius=r, phase=replace(c,radius=r).stationary_phase(),
                                   polar=phase(replace(c,radius=r).frames(1024),"polar"))
                              for r in (".05",".5",".9","2")],
                missing_rank=brief(lineage([*B[:-1],B[-1,:,:1]])),
                collapsed=brief(lineage(B@np.diag([1.,1e-13]))),
                undersampled=brief(lineage(realify(c.frames(6)))))


def precision_null():
    # Two based loops with opposite orientations. Join by a path and its inverse
    # at fixed X,Y. The normalized jet is identical along those connectors.
    stable = Circle("kp","1e-8",ell="1e-8")
    shifted = replace(stable,time="1")
    try:
        shifted.frames(256)
    except ValueError as e:
        rejection = str(e)
    else:
        raise AssertionError("condition gate missed")
    rows = []
    for digits in [15,16,18,20,24,32,40,60]:
        with mp.workdps(80):
            a, b = [fine(c,256,digits,True) for c in (stable,shifted)]
            rows.append(dict(digits=digits,spurious_chord=float(abs(mp.expj(a)-mp.expj(b)))))
    return dict(shifted=asdict(shifted),double_gate=rejection, nodes_per_circle=256,
                condition_estimate=shifted.condition(),unprotected=rows,
                adaptive_reference=reference(shifted))


def bench():
    data, costs, matched = {}, [], []
    for name,c in CASES.items():
        truth = reference(c)
        angle = float(truth["phase"])
        if c.family=="stationary" and distance(c.stationary_phase(),angle)>1e-13:
            raise AssertionError("closed form mismatch")
        rows = []
        for N in [2**j for j in range(3,14)]:
            n = c.frames(N)
            gate = lineage(realify(n))
            row = brief(gate)
            if gate["status"]=="admitted":
                row["error"] = {m:distance(phase(n,m),angle) for m in METHODS}
                if abs(1-np.cos(phase(n,"polar"))-gate["loss"])>1e-10:
                    raise AssertionError("realification")
                for m in METHODS:
                    # End-to-end from contour samples including common gate, plus kernel alone.
                    def run(m=m):
                        frames = c.frames(N)
                        if lineage(realify(frames))["status"]!="admitted":
                            raise ValueError("unexpected rejection")
                        return phase(frames,m)
                    us = np.median(timeit.repeat(run,number=1,repeat=3))*1e6
                    kernel = np.median(timeit.repeat(lambda:phase(n,m),number=5,repeat=5))*2e5
                    costs.append(dict(case=name,nodes=N,method=m,total_us=round(float(us),2),
                                      kernel_us=round(float(kernel),2)))
            rows.append(row)
        for tol in (1e-4,1e-6,1e-8):
            for m in METHODS:
                hit = next((r for r in rows if "error" in r and r["error"][m]<=tol),None)
                matched.append(dict(case=name,tolerance=tol,method=m,
                                    nodes=hit["nodes"] if hit else None,
                                    error=hit["error"][m] if hit else None))
        data[name] = dict(config=asdict(c),clearance=c.clearance(),truth=truth,grid=rows)
    save("convergence.json",data)
    save("matched.json",matched)
    save("timings.json",dict(platform=platform.platform(),cpu=platform.processor(),
                             python=platform.python_version(),rows=costs))


if __name__=="__main__":
    p = argparse.ArgumentParser()
    p.add_argument("--rsit", type=Path, help="local RSITopology clone containing the pin")
    p.add_argument("--parity-only",action="store_true")
    args = p.parse_args()
    if args.rsit:
        save("pinned.json",pinned_parity(args.rsit))
        print("Pinned graph and polar parity passed.")
    elif args.parity_only:
        p.error("--parity-only requires --rsit")
    if not args.parity_only:
        save("controls.json",controls())
        save("precision.json",precision_null())
        save("continuation.json",wave_tests())
        bench()
        print("Wrote numerical results to",OUT)
