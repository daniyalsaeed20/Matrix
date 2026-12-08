fn main() {
    println!("rusqlite={}", rusqlite::version());
    let c = rusqlite::Connection::open_in_memory().unwrap();
    let v: String = c.query_row("select sqlite_version()", [], |r| r.get(0)).unwrap();
    println!("sqlite_version={}", v);
    let fts: i64 = c.query_row(
        "select count(*) from pragma_compile_options where compile_options = 'ENABLE_FTS5'",
        [],
        |r| r.get(0),
    ).unwrap_or(0);
    println!("fts5_enabled={}", fts > 0);
    c.execute_batch("create virtual table t using fts5(x); insert into t values ('hello matrix');").unwrap();
    let hit: String = c.query_row("select x from t where t match 'matrix'", [], |r| r.get(0)).unwrap();
    println!("fts5_hit={}", hit);
}
