import std;
import format_tsv from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    for i in 64 { var t = format_tsv::Table { .. }; var e = format_tsv::Error { .. }; var s = str("1");
        for j in i % 8 { s.append("\t2"); } let ok = format_tsv::split_tabs(s, i / 8 + 1, t, e);
        law(i, i / 8 == i % 8, ok, if ok { t.cols == i % 8 + 1 && t.rows == 1 && t.cells[0][..] == "1" } else { t.rows == 0 && e.row == 1 }); }
    var d = format_tsv::Table { .. }; var e2 = format_tsv::Error { .. };
    let ok2 = format_tsv::split_tabs("42\ttrue\n7\tfalse\n", 2, d, e2);
    let iv, iok = format_tsv::integer(d, 0, 0);
    let bv, bok = format_tsv::boolean(d, 0, 1);
    let cv, cok = format_tsv::cell(d, 1, 0);
    let sok = format_tsv::set_cell(d, 1, 1, "1");
    let bv2, bok2 = format_tsv::boolean(d, 1, 1);
    var row_out: u8[>..] = [];
    let wok = format_tsv::write_row(d, 1, row_out);
    law(64, true, ok2, iok && iv == 42 && bok && bv && cok && cv == "7" && sok && bok2 && bv2 && wok && row_out[..] == "7\t1\n");
}
