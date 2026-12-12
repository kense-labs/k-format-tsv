import std;
import format_tsv from "..";

fn main() {
    var t = format_tsv::Table { .. }; var err = format_tsv::Error { .. };
    assert(format_tsv::split_tabs("1\t\"a\t\"\"b\"\r\n2\t\n", 2, t, err) && t.rows == 2 && t.cells[1][..] == "a\t\"b" && t.cells[3].len == 0);
    let x, ok = format_tsv::integer(t, 1, 0); assert(ok && x == 2);
    var out: u8[>..] = []; format_tsv::write_rows(t, out); var u = format_tsv::Table { .. };
    assert(format_tsv::split_tabs(out, 2, u, err) && u.cells[1][..] == t.cells[1][..]);
    assert(!format_tsv::split_tabs("1\t2\n\"bad", 2, t, err) && t.rows == 2 && err.row == 2);
    print("E2E OK");
}
