//! Tag writing for downloads (`.opus`, `.ogg`, `.m4a`, `.mp3`, `.flac`).

use std::path::Path;

use lofty::config::WriteOptions;
use lofty::picture::{MimeType, Picture, PictureType};
use lofty::prelude::*;
use lofty::tag::{ItemValue, Tag, TagItem};
use serde::Deserialize;

#[derive(Debug, Default, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct TrackTags {
    pub title: Option<String>,
    #[serde(default)]
    pub artists: Vec<String>,
    pub album: Option<String>,
    pub album_artist: Option<String>,
    pub year: Option<u32>,
    pub track_no: Option<u32>,
    pub track_total: Option<u32>,
    pub disc_no: Option<u32>,
    /// Plain or LRC lyrics.
    pub lyrics: Option<String>,
    /// Path to a JPEG or PNG cover.
    pub cover_path: Option<String>,
    /// ReplayGain track gain in dB (YouTube's loudness, negated).
    pub replay_gain_db: Option<f64>,
    /// Free-text comment, e.g. the source link.
    pub comment: Option<String>,
}

pub fn write(path: &Path, t: &TrackTags) -> Result<(), String> {
    let mut file = lofty::read_from_path(path).map_err(|e| format!("read {}: {e}", path.display()))?;
    let kind = file.primary_tag_type();
    if file.tag(kind).is_none() {
        file.insert_tag(Tag::new(kind));
    }
    let tag = file.tag_mut(kind).ok_or("no tag")?;
    if let Some(v) = &t.title {
        tag.set_title(v.clone());
    }
    if !t.artists.is_empty() {
        tag.remove_key(&ItemKey::TrackArtist);
        tag.set_artist(t.artists.join(", "));
        // Vorbis comments can carry one ARTISTS entry per artist.
        for a in &t.artists {
            tag.push(TagItem::new(ItemKey::TrackArtists, ItemValue::Text(a.clone())));
        }
    }
    if let Some(v) = &t.album {
        tag.set_album(v.clone());
    }
    if let Some(v) = &t.album_artist {
        tag.insert_text(ItemKey::AlbumArtist, v.clone());
    }
    if let Some(v) = t.year {
        tag.insert_text(ItemKey::Year, v.to_string());
        tag.insert_text(ItemKey::RecordingDate, v.to_string());
    }
    if let Some(v) = t.track_no {
        tag.set_track(v);
    }
    if let Some(v) = t.track_total {
        tag.set_track_total(v);
    }
    if let Some(v) = t.disc_no {
        tag.set_disk(v);
    }
    if let Some(v) = &t.lyrics {
        tag.insert_text(ItemKey::Lyrics, v.clone());
    }
    if let Some(v) = &t.comment {
        tag.set_comment(v.clone());
    }
    if let Some(db) = t.replay_gain_db {
        tag.insert_text(ItemKey::ReplayGainTrackGain, format!("{db:.2} dB"));
    }
    if let Some(p) = &t.cover_path {
        let data = std::fs::read(p).map_err(|e| format!("cover {p}: {e}"))?;
        let mime = if data.starts_with(&[0x89, b'P', b'N', b'G']) { MimeType::Png } else { MimeType::Jpeg };
        while tag.picture_count() > 0 {
            tag.remove_picture(0);
        }
        tag.push_picture(Picture::new_unchecked(PictureType::CoverFront, Some(mime), None, data));
    }
    file.save_to_path(path, WriteOptions::default()).map_err(|e| format!("save {}: {e}", path.display()))
}
