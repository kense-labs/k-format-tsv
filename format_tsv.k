namespace format_tsv;

import std;
import csv;

struct Table { cells: u8[..255][256] = [default<u8[..255]>(); 256], rows: i64 = 0, cols: i64 = 0 }
struct Error { row: i64 = 0, col: i64 = 0 }
fn split_tabs(s: const u8[:], columns: i64, t: Table&, err: Error&) -> bool {
    err = Error { 1, 1 }; if columns < 1 || columns > 256 { return false; }
    var tmp = Table { .. }; tmp.cols = columns; var good = true;
    let ok = csv::each_record(s, '\t') { fields =>
        if good {
            err.row = tmp.rows + 1; err.col = 1;
            if fields.len != columns || (tmp.rows + 1) * columns > 256 { good = false; err.col = min(fields.len, columns) + 1; }
            else {
                let base = tmp.rows * columns;
                for j in columns {
                    let f = fields[j];
                    var has_q = false; for c in f { if c == 34 { has_q = true; break; } }
                    if !has_q {
                        if f.len > 255 { good = false; err.col = j + 1; break; }
                        tmp.cells[(base + j) & 255] = f;
                    } else {
                        var value: u8[>..] = []; var k: i64 = 0; let fl = f.len;
                        while k >= 0 && k < fl { value.push(f[k]); if f[k] == 34 { k += 1; } k += 1; }
                        if value.len > 255 { good = false; err.col = j + 1; break; }
                        tmp.cells[(base + j) & 255] = value[..];
                    }
                }
                tmp.rows += 1; }
        }
    };
    if !ok && good { err.row = tmp.rows + 1; err.col = 0; }
    if !ok || !good { return false; }
    t = tmp; err = Error { .. }; return true;
}
inline fn integer(t: Table&, row: i64, col: i64) -> i64, bool {
    if row < 0 || row >= t.rows || col < 0 || col >= t.cols { return 0, false; }
    return parse_int(t.cells[(row * t.cols + col) & 255][..]);
}
fn write_rows(t: Table&, out: u8[>..]&) {
    for r in t.rows {
        let base = r * t.cols;
        for j in t.cols { if j > 0 { out.push('\t'); } csv::format_field(out, t.cells[(base + j) & 255][..], '\t'); }
        out.push('\n');
    }
}
