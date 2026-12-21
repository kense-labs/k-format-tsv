namespace format_tsv;

import std;
import csv;

struct Table { cells: u8[..255][256] = [default<u8[..255]>(); 256], rows: i64 = 0, cols: i64 = 0 }
struct Error { row: i64 = 0, col: i64 = 0 }

inline fn parse_into(s: const u8[:], columns: i64, dst: Table&, err: Error&) -> bool {
    dst.rows = 0;
    dst.cols = columns;
    var good = true;
    let ok = csv::each_record(s, '\t') { fields =>
        if good {
            err.row = dst.rows + 1;
            err.col = 1;
            if fields.len != columns || (dst.rows + 1) * columns > 256 {
                good = false;
                err.col = min(fields.len, columns) + 1;
            } else {
                let base = dst.rows * columns;
                for j in columns {
                    let f = fields[j];
                    var has_q = false;
                    for c in f { if c == 34 { has_q = true; break; } }
                    if !has_q {
                        if f.len > 255 { good = false; err.col = j + 1; break; }
                        dst.cells[(base + j) & 255] = f;
                    } else {
                        var value: u8[..255] = [];
                        var k: i64 = 0;
                        let fl = f.len;
                        var overflow = false;
                        while k >= 0 && k < fl {
                            if value.len >= 255 { overflow = true; break; }
                            value.push(f[k]);
                            if f[k] == 34 { k += 1; }
                            k += 1;
                        }
                        if overflow { good = false; err.col = j + 1; break; }
                        dst.cells[(base + j) & 255] = value[..];
                    }
                }
                if good { dst.rows += 1; }
            }
        }
    };
    if !ok && good { err.row = dst.rows + 1; err.col = 0; }
    return ok && good;
}

fn split_tabs(s: const u8[:], columns: i64, t: Table&, err: Error&) -> bool {
    err = Error { 1, 1 };
    if columns < 1 || columns > 256 { return false; }
    if t.rows == 0 {
        let saved_cols = t.cols;
        if !parse_into(s, columns, t, err) {
            t.rows = 0;
            t.cols = saved_cols;
            return false;
        }
        err = Error { .. };
        return true;
    }
    var tmp = Table { .. };
    if !parse_into(s, columns, tmp, err) { return false; }
    let count = tmp.rows * columns;
    for i in count { t.cells[i & 255] = tmp.cells[i & 255]; }
    t.rows = tmp.rows;
    t.cols = tmp.cols;
    err = Error { .. };
    return true;
}

inline fn cell(t: Table&, row: i64, col: i64) -> const u8[:], bool {
    if row < 0 || row >= t.rows || col < 0 || col >= t.cols { return "", false; }
    return t.cells[(row * t.cols + col) & 255][..], true;
}

inline fn set_cell(t: Table&, row: i64, col: i64, value: const u8[:]) -> bool {
    if row < 0 || row >= t.rows || col < 0 || col >= t.cols || value.len > 255 { return false; }
    t.cells[(row * t.cols + col) & 255] = value;
    return true;
}

inline fn integer(t: Table&, row: i64, col: i64) -> i64, bool {
    if row < 0 || row >= t.rows || col < 0 || col >= t.cols { return 0, false; }
    return parse_int(t.cells[(row * t.cols + col) & 255][..]);
}

inline fn boolean(t: Table&, row: i64, col: i64) -> bool, bool {
    if row < 0 || row >= t.rows || col < 0 || col >= t.cols { return false, false; }
    let s = t.cells[(row * t.cols + col) & 255][..];
    if s == "true" || s == "1" { return true, true; }
    if s == "false" || s == "0" { return false, true; }
    return false, false;
}

inline fn write_row(t: Table&, row: i64, out: u8[>..]&) -> bool {
    if row < 0 || row >= t.rows { return false; }
    let base = row * t.cols;
    for j in t.cols {
        if j > 0 { out.push('\t'); }
        csv::format_field(out, t.cells[(base + j) & 255][..], '\t');
    }
    out.push('\n');
    return true;
}

fn write_rows(t: Table&, out: u8[>..]&) {
    for r in t.rows {
        let base = r * t.cols;
        for j in t.cols {
            if j > 0 { out.push('\t'); }
            csv::format_field(out, t.cells[(base + j) & 255][..], '\t');
        }
        out.push('\n');
    }
}
