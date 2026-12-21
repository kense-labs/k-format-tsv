import std;
import format_tsv from "..";

fn main() {
    var t = format_tsv::Table { .. }; var err = format_tsv::Error { .. };
    assert(format_tsv::split_tabs("1\t\"a\t\"\"b\"\r\n2\t\n", 2, t, err) && t.rows == 2 && t.cells[1][..] == "a\t\"b" && t.cells[3].len == 0);
    let x, ok = format_tsv::integer(t, 1, 0); assert(ok && x == 2);
    let c, cok = format_tsv::cell(t, 0, 1); assert(cok && c == "a\t\"b");
    let _, cok2 = format_tsv::cell(t, 5, 0); assert(!cok2);
    assert(format_tsv::set_cell(t, 1, 1, "true"));
    assert(!format_tsv::set_cell(t, 5, 0, "x"));
    let bv, bok = format_tsv::boolean(t, 1, 1); assert(bok && bv);
    let _, bok2 = format_tsv::boolean(t, 0, 1); assert(!bok2);
    var row_out: u8[>..] = []; assert(format_tsv::write_row(t, 1, row_out) && row_out[..] == "2\ttrue\n");
    assert(!format_tsv::write_row(t, 9, row_out));
    var out: u8[>..] = []; format_tsv::write_rows(t, out); var u = format_tsv::Table { .. };
    assert(format_tsv::split_tabs(out, 2, u, err) && u.cells[1][..] == t.cells[1][..] && u.cells[3][..] == "true");
    assert(!format_tsv::split_tabs("1\t2\n\"bad", 2, t, err) && t.rows == 2 && err.row == 2);
    print("E2E OK");
}
