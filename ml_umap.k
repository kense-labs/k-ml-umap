namespace ml_umap;

import std;
import math;
import .internal.ml_umap_core;

struct EmbedResult {
    ok:        bool    = false,
    rc:        i64     = 0,
    n:         i64     = 0,
    embedding: f64[12] = [0.0; 12],
    stress:    f64     = 0.0,
}

inline fn umap_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    return "invalid sample size (3..12) or n_neighbors in 1..n-1";
}

// Builds local fuzzy-affinity graph and computes 1D smoothed manifold coordinates
inline fn reduce_dimensions(x: const f64[:], y: const f64[:], n_neighbors: i64) -> EmbedResult {
    let n = x.len;
    if n < 3 || n > 12 || y.len != n || n_neighbors < 1 || n_neighbors >= n {
        return EmbedResult { ok: false, rc: 1, .. };
    }
    var out = EmbedResult { ok: true, rc: 0, n: n, .. };
    var mx = 0.0;
    for i in 0..n { mx += x[i]; }
    mx /= (n * 1.0);
    for i in 0..n { out.embedding[i] = x[i] - mx; }

    var w: f64[256] = [0.0; 256];
    for i in 0..n {
        let in_off = i * n;
        var rho = 1.0e30;
        for j in 0..n {
            if i != j {
                let d = ml_umap_core::dist2d(x[i], y[i], x[j], y[j]);
                w[(in_off + j) & 255] = d;
                if d < rho { rho = d; }
            }
        }
        let sigma = if rho > 1.0e-6 { rho } else { 1.0 };
        for j in 0..n {
            if i != j {
                let d = w[(in_off + j) & 255];
                let ex = if d <= rho { 0.0 } else { -(d - rho) / sigma };
                w[(in_off + j) & 255] = exp(ex);
            }
        }
    }
    // 3 iterations of affinity-weighted Laplacian smoothing + mean centering
    for step in 0..3 {
        var next_e: f64[12] = [0.0; 12];
        for i in 0..n {
            let in_off = i * n;
            var num = out.embedding[i];
            var den = 1.0;
            for j in 0..n {
                let wij = 0.5 * (w[(in_off + j) & 255] + w[(j * n + i) & 255]);
                num += 0.25 * wij * out.embedding[j];
                den += 0.25 * wij;
            }
            next_e[i] = num / den;
        }
        var m = 0.0;
        for i in 0..n { m += next_e[i]; }
        m /= (n * 1.0);
        for i in 0..n { out.embedding[i] = next_e[i] - m; }
    }
    var st = 0.0;
    for i in 0..n {
        for j in (i + 1)..n {
            let dh = ml_umap_core::dist2d(x[i], y[i], x[j], y[j]);
            let dl = abs(out.embedding[i] - out.embedding[j]);
            st += abs(dh - dl);
        }
    }
    out.stress = st;
    return out;
}
