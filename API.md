# format_tsv API

Import as `format_tsv`.

```k
struct Table { cells: u8[..255][256], rows: i64, cols: i64 }
struct Error { row: i64, col: i64 }

fn split_tabs(s: const u8[:], columns: i64, t: Table&, err: Error&) -> bool
fn write_rows(t: Table&, out: u8[>..]&)
fn write_row(t: Table&, row: i64, out: u8[>..]&) -> bool
fn cell(t: Table&, row: i64, col: i64) -> const u8[:], bool
fn set_cell(t: Table&, row: i64, col: i64, value: const u8[:]) -> bool
fn integer(t: Table&, row: i64, col: i64) -> i64, bool
fn boolean(t: Table&, row: i64, col: i64) -> bool, bool
```
