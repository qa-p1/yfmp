//! End-to-end checks on real files. Fixtures are made with ffmpeg when it's
//! installed (CI and dev machines); the tests skip otherwise.

use std::path::{Path, PathBuf};
use std::process::Command;

use yfmp_core::{remux_file, tags};

fn ffmpeg() -> bool {
    Command::new("ffmpeg").arg("-version").output().map(|o| o.status.success()).unwrap_or(false)
}

fn tmp(name: &str) -> PathBuf {
    let d = std::env::temp_dir().join(format!("yfmp_core_{}", std::process::id()));
    std::fs::create_dir_all(&d).unwrap();
    d.join(name)
}

fn make(args: &[&str], out: &Path) {
    let ok = Command::new("ffmpeg").args(["-v", "error", "-y"]).args(args).arg(out).status().unwrap().success();
    assert!(ok, "ffmpeg failed for {}", out.display());
}

fn probe(path: &Path, entries: &str) -> String {
    let o = Command::new("ffprobe").args(["-v", "error", "-show_entries", entries, "-of", "default=nw=1"]).arg(path).output().unwrap();
    String::from_utf8_lossy(&o.stdout).to_string()
}

fn decodes_cleanly(path: &Path) -> bool {
    let o = Command::new("ffmpeg").args(["-v", "error", "-i"]).arg(path).args(["-f", "null", "-"]).output().unwrap();
    o.status.success() && o.stderr.is_empty()
}

#[test]
fn webm_opus_becomes_a_clean_ogg_opus_with_the_same_length() {
    if !ffmpeg() {
        return;
    }
    let webm = tmp("a.webm");
    make(&["-f", "lavfi", "-i", "sine=frequency=440:duration=7", "-ac", "2", "-c:a", "libopus", "-b:a", "160k", "-dash", "1"], &webm);
    let ogg = tmp("a.opus");
    remux_file(&webm, &ogg).unwrap();
    assert!(probe(&ogg, "stream=codec_name").contains("codec_name=opus"));
    let dur: f64 = probe(&ogg, "format=duration").trim().trim_start_matches("duration=").parse().unwrap();
    assert!((dur - 7.0).abs() < 0.05, "duration {dur}");
    assert!(decodes_cleanly(&ogg));
}

#[test]
fn rejects_files_that_are_not_webm_opus() {
    let bogus = tmp("bogus.webm");
    std::fs::write(&bogus, b"not a webm").unwrap();
    assert!(remux_file(&bogus, &tmp("bogus.opus")).is_err());
    assert!(!tmp("bogus.tmp").exists());
}

fn tag_roundtrip(ext: &str, args: &[&str]) {
    if !ffmpeg() {
        return;
    }
    let f = tmp(&format!("t.{ext}"));
    make(args, &f);
    let cover = tmp("cover.jpg");
    make(&["-f", "lavfi", "-i", "color=c=red:s=64x64", "-frames:v", "1"], &cover);
    let t = tags::TrackTags {
        title: Some("Song — ünïcode".into()),
        artists: vec!["Aria Vale".into(), "Kiro Sun".into()],
        album: Some("Neon Drift".into()),
        album_artist: Some("Aria Vale".into()),
        year: Some(2026),
        track_no: Some(3),
        track_total: Some(10),
        lyrics: Some("[00:01.00]hello".into()),
        cover_path: Some(cover.to_string_lossy().into()),
        replay_gain_db: Some(-3.5),
        ..Default::default()
    };
    tags::write(&f, &t).unwrap();
    // Writing twice must not duplicate anything.
    tags::write(&f, &t).unwrap();
    let out = probe(&f, "format_tags:stream_tags").to_lowercase();
    assert!(out.contains("song — ünïcode"), "{out}");
    assert!(out.contains("neon drift"), "{out}");
    assert!(out.contains("aria vale"), "{out}");
    assert!(decodes_cleanly(&f));
    let file = lofty::read_from_path(&f).unwrap();
    use lofty::prelude::*;
    let tag = file.primary_tag().unwrap();
    assert_eq!(tag.picture_count(), 1);
    assert_eq!(tag.track(), Some(3));
}

#[test]
fn tags_an_ogg_opus_file() {
    tag_roundtrip("opus", &["-f", "lavfi", "-i", "sine=duration=3", "-c:a", "libopus"]);
}

#[test]
fn tags_a_fragmented_m4a_like_youtube_serves() {
    tag_roundtrip("m4a", &["-f", "lavfi", "-i", "sine=duration=3", "-c:a", "aac", "-f", "mp4", "-movflags", "frag_keyframe+empty_moov+default_base_moof+dash"]);
}
