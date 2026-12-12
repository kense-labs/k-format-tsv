import std;
import format_tsv from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    for i in 64 { var t = format_tsv::Table { .. }; var e = format_tsv::Error { .. }; var s = str("1");
        for j in i % 8 { s.append("\t2"); } let ok = format_tsv::split_tabs(s, i / 8 + 1, t, e);
        law(i, i / 8 == i % 8, ok, if ok { t.cols == i % 8 + 1 && t.rows == 1 && t.cells[0][..] == "1" } else { t.rows == 0 && e.row == 1 }); }
}
