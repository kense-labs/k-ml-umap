import std;
import ml_umap from "..";

fn main() {
    let x = [0.0, 1.0, 5.0, 6.0];
    let y = [0.0, 0.1, 0.0, 0.1];
    let r = ml_umap::reduce_dimensions(x[..], y[..], 2);
    assert(r.ok && r.n == 4 && r.embedding[0] < r.embedding[3] && r.stress >= 0.0);

    let bad = ml_umap::reduce_dimensions(x[..], y[..], 4);
    assert(!bad.ok && bad.rc == 1);
    assert(ml_umap::umap_diagnostic(bad.rc) == "invalid sample size (3..12) or n_neighbors in 1..n-1");
    print("E2E OK");
}
