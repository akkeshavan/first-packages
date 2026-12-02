// first-sqlite C wrapper: bridges First's type system to the SQLite3 C API.
// All functions use int64_t for handles/booleans to match First's Int type.
// Strings are returned as malloc'd char* (taken by the First runtime).

#include <sqlite3.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <stdio.h>

// Simple open-handle table (supports up to 64 concurrent connections).
#define FIRST_SQLITE_MAX_DBS 64
static sqlite3* db_handles[FIRST_SQLITE_MAX_DBS] = {0};

static int alloc_slot(sqlite3* db) {
    for (int i = 1; i < FIRST_SQLITE_MAX_DBS; i++) {
        if (!db_handles[i]) { db_handles[i] = db; return i; }
    }
    return 0;
}

// Open a database at `path`. Returns a handle (> 0) on success, 0 on error.
int64_t sqliteOpen(const char* path) {
    if (!path) return 0;
    sqlite3* db = NULL;
    if (sqlite3_open(path, &db) != SQLITE_OK) {
        if (db) sqlite3_close(db);
        return 0;
    }
    int slot = alloc_slot(db);
    if (!slot) { sqlite3_close(db); return 0; }
    return (int64_t)slot;
}

// Close the database associated with `handle`.
void sqliteClose(int64_t handle) {
    if (handle <= 0 || handle >= FIRST_SQLITE_MAX_DBS || !db_handles[handle]) return;
    sqlite3_close(db_handles[handle]);
    db_handles[handle] = NULL;
}

// Execute a non-query SQL statement (CREATE, INSERT, UPDATE, DELETE …).
// Returns 1 on success, 0 on error.
int64_t sqliteExec(int64_t handle, const char* sql) {
    if (handle <= 0 || handle >= FIRST_SQLITE_MAX_DBS || !db_handles[handle] || !sql)
        return 0;
    char* errmsg = NULL;
    int rc = sqlite3_exec(db_handles[handle], sql, NULL, NULL, &errmsg);
    if (errmsg) sqlite3_free(errmsg);
    return (rc == SQLITE_OK) ? 1 : 0;
}

// Row accumulator used by sqliteQuery.
struct RowBuffer {
    char*  data;    // growing string buffer
    size_t len;
    size_t cap;
};

static void rb_append(struct RowBuffer* rb, const char* s, size_t n) {
    while (rb->len + n + 1 > rb->cap) {
        rb->cap = rb->cap * 2 + 256;
        rb->data = (char*)realloc(rb->data, rb->cap);
    }
    memcpy(rb->data + rb->len, s, n);
    rb->len += n;
    rb->data[rb->len] = '\0';
}

static int query_row_cb(void* ctx, int ncols, char** vals, char** colnames) {
    (void)colnames;
    struct RowBuffer* rb = (struct RowBuffer*)ctx;
    for (int i = 0; i < ncols; i++) {
        const char* v = vals[i] ? vals[i] : "NULL";
        rb_append(rb, v, strlen(v));
        if (i < ncols - 1) rb_append(rb, "|", 1);
    }
    rb_append(rb, "\n", 1);
    return 0;
}

// Execute a SELECT query. Returns rows as "col1|col2\ncol1|col2\n..." (malloc'd).
// Returns "" (empty malloc'd string) on error or no rows.
char* sqliteQuery(int64_t handle, const char* sql) {
    struct RowBuffer rb = {NULL, 0, 0};
    rb_append(&rb, "", 0); // ensure non-NULL

    if (handle <= 0 || handle >= FIRST_SQLITE_MAX_DBS || !db_handles[handle] || !sql)
        return rb.data;

    char* errmsg = NULL;
    sqlite3_exec(db_handles[handle], sql, query_row_cb, &rb, &errmsg);
    if (errmsg) sqlite3_free(errmsg);

    // Strip trailing newline so strSplit doesn't produce a trailing empty string
    if (rb.len > 0 && rb.data[rb.len - 1] == '\n') {
        rb.len--;
        rb.data[rb.len] = '\0';
    }
    return rb.data;
}

// Return the last SQLite error message for `handle` (static string, not malloc'd).
// First treats this as a String by copying — safe because the runtime copies it immediately.
const char* sqliteErrMsg(int64_t handle) {
    if (handle <= 0 || handle >= FIRST_SQLITE_MAX_DBS || !db_handles[handle])
        return "invalid handle";
    return sqlite3_errmsg(db_handles[handle]);
}

// Return the rowid of the last INSERT, or 0 if none.
int64_t sqliteLastRowid(int64_t handle) {
    if (handle <= 0 || handle >= FIRST_SQLITE_MAX_DBS || !db_handles[handle]) return 0;
    return (int64_t)sqlite3_last_insert_rowid(db_handles[handle]);
}
