import std;
import ml_umap from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let x = [0.0, 1.0, 4.0, 5.0];
    let y = [0.0, 0.0, 0.0, 0.0];
    for nn in 0..6 {
        for valid_n in 0..2 {
            let res = if valid_n == 1 {
                ml_umap::reduce_dimensions(x[..], y[..], nn)
            } else {
                ml_umap::reduce_dimensions(x[0..2], y[0..2], nn)
            };
            let expected = valid_n == 1 && nn >= 1 && nn < 4;
            let post = if expected {
                res.rc == 0 && res.n == 4 && res.stress >= 0.0 && res.embedding[0] < res.embedding[3]
            } else {
                res.rc == 1
            };
            law(idx, expected, res.ok, post);
            idx += 1;
        }
    }
}
