//! YFMP's native core: turns YouTube's WebM/Opus downloads into Ogg Opus
//! files any player can read (no re-encode), and writes tags (title,
//! artists, album, cover, lyrics, ReplayGain) into `.opus` and `.m4a`.
//!
//! The C ABI returns null on success or an error message that the caller
//! frees with `yfmp_free_string`. Panics never cross the boundary.

use std::ffi::{c_char, CStr, CString};
use std::fs::File;
use std::io::{BufReader, BufWriter, Write};
use std::panic::{catch_unwind, AssertUnwindSafe};
use std::path::Path;

pub mod remux;
pub mod tags;

fn run<F: FnOnce() -> Result<(), String>>(f: F) -> *mut c_char {
    let msg = match catch_unwind(AssertUnwindSafe(f)) {
        Ok(Ok(())) => return std::ptr::null_mut(),
        Ok(Err(e)) => e,
        Err(_) => "native core panicked".to_string(),
    };
    CString::new(msg.replace('\0', " ")).map(CString::into_raw).unwrap_or(std::ptr::null_mut())
}

unsafe fn arg<'a>(p: *const c_char) -> Result<&'a str, String> {
    if p.is_null() {
        return Err("null argument".into());
    }
    CStr::from_ptr(p).to_str().map_err(|_| "argument is not UTF-8".to_string())
}

/// Rewrites the WebM/Opus file at `input` as Ogg Opus at `output`.
///
/// # Safety
/// Both arguments must be valid NUL-terminated UTF-8 strings.
#[no_mangle]
pub unsafe extern "C" fn yfmp_remux_webm_to_ogg(input: *const c_char, output: *const c_char) -> *mut c_char {
    run(|| {
        let (i, o) = (arg(input)?, arg(output)?);
        remux_file(Path::new(i), Path::new(o))
    })
}

pub fn remux_file(i: &Path, o: &Path) -> Result<(), String> {
    let src = BufReader::new(File::open(i).map_err(|e| format!("open {}: {e}", i.display()))?);
    let tmp = o.with_extension("tmp");
    let mut dst = BufWriter::new(File::create(&tmp).map_err(|e| format!("create {}: {e}", tmp.display()))?);
    let r = remux::webm_to_ogg(src, &mut dst).and_then(|_| dst.flush().map_err(|e| e.to_string()));
    drop(dst);
    if let Err(e) = r {
        let _ = std::fs::remove_file(&tmp);
        return Err(e);
    }
    std::fs::rename(&tmp, o).map_err(|e| format!("rename: {e}"))
}

/// Writes the tags described by the JSON in `json` into the file at `path`.
/// See [`tags::TrackTags`] for the fields.
///
/// # Safety
/// Both arguments must be valid NUL-terminated UTF-8 strings.
#[no_mangle]
pub unsafe extern "C" fn yfmp_write_tags(path: *const c_char, json: *const c_char) -> *mut c_char {
    run(|| {
        let (p, j) = (arg(path)?, arg(json)?);
        let t: tags::TrackTags = serde_json::from_str(j).map_err(|e| format!("bad tags: {e}"))?;
        tags::write(Path::new(p), &t)
    })
}

/// Frees a string returned by this library.
///
/// # Safety
/// `s` must come from this library and be freed once.
#[no_mangle]
pub unsafe extern "C" fn yfmp_free_string(s: *mut c_char) {
    if !s.is_null() {
        drop(CString::from_raw(s));
    }
}

/// The library's ABI version, so Dart can refuse a mismatched build.
#[no_mangle]
pub extern "C" fn yfmp_core_version() -> u32 {
    1
}
