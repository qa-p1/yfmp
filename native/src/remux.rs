//! WebM (Matroska) Opus → Ogg Opus, packet for packet (RFC 7845).

use std::io::{Read, Seek, Write};

use matroska_demuxer::{Frame, MatroskaFile, TrackType};
use ogg::writing::{PacketWriteEndInfo, PacketWriter};

/// Samples (at 48 kHz) in one Opus packet, from its TOC byte (RFC 6716 §3.1).
pub fn opus_packet_samples(packet: &[u8]) -> Option<u64> {
    let toc = *packet.first()?;
    let config = toc >> 3;
    let frame: u64 = match config {
        0..=11 => [480, 960, 1920, 2880][(config % 4) as usize],
        12..=15 => [480, 960][(config % 2) as usize],
        _ => [120, 240, 480, 960][(config % 4) as usize],
    };
    let frames: u64 = match toc & 3 {
        0 => 1,
        1 | 2 => 2,
        _ => u64::from(*packet.get(1)? & 0x3f),
    };
    let total = frame * frames;
    // RFC 6716: a packet never holds more than 120 ms.
    if frames == 0 || total > 5760 {
        return None;
    }
    Some(total)
}

/// Minimal OpusTags header; real tags are written afterwards by lofty.
fn opus_tags() -> Vec<u8> {
    let vendor = b"yfmp";
    let mut v = Vec::with_capacity(8 + 4 + vendor.len() + 4);
    v.extend_from_slice(b"OpusTags");
    v.extend_from_slice(&(vendor.len() as u32).to_le_bytes());
    v.extend_from_slice(vendor);
    v.extend_from_slice(&0u32.to_le_bytes());
    v
}

pub fn webm_to_ogg<R: Read + Seek, W: Write>(src: R, dst: W) -> Result<(), String> {
    let mut mkv = MatroskaFile::open(src).map_err(|e| format!("not a WebM file: {e}"))?;
    let track = mkv
        .tracks()
        .iter()
        .find(|t| t.track_type() == TrackType::Audio && t.codec_id() == "A_OPUS")
        .ok_or("no Opus audio track")?;
    let number = track.track_number().get();
    let head = track.codec_private().ok_or("Opus track has no OpusHead")?.to_vec();
    if head.len() < 19 || &head[..8] != b"OpusHead" {
        return Err("invalid OpusHead".into());
    }
    let pre_skip = u64::from(u16::from_le_bytes([head[10], head[11]]));
    let serial = 0x5946_4d50; // "YFMP"
    let mut w = PacketWriter::new(dst);
    let io = |e: std::io::Error| e.to_string();
    w.write_packet(head, serial, PacketWriteEndInfo::EndPage, 0).map_err(io)?;
    w.write_packet(opus_tags(), serial, PacketWriteEndInfo::EndPage, 0).map_err(io)?;

    let mut frame = Frame::default();
    let mut pending: Option<Vec<u8>> = None;
    // Granule positions count every decoded sample, pre-skip included.
    let _ = pre_skip;
    let mut granule = 0u64;
    let mut in_page = 0u32;
    let mut wrote = 0u64;
    loop {
        let more = mkv.next_frame(&mut frame).map_err(|e| format!("bad WebM frame: {e}"))?;
        if more && frame.track != number {
            continue;
        }
        // Write the previous packet now that we know whether it's the last.
        if let Some(p) = pending.take() {
            granule += opus_packet_samples(&p).ok_or("bad Opus packet")?;
            in_page += 1;
            let end = if !more {
                PacketWriteEndInfo::EndStream
            } else if in_page >= 50 {
                // About a second per page keeps seeking cheap.
                PacketWriteEndInfo::EndPage
            } else {
                PacketWriteEndInfo::NormalPacket
            };
            if !matches!(end, PacketWriteEndInfo::NormalPacket) {
                in_page = 0;
            }
            w.write_packet(p, serial, end, granule).map_err(io)?;
            wrote += 1;
        }
        if !more {
            break;
        }
        pending = Some(std::mem::take(&mut frame.data));
    }
    if wrote == 0 {
        return Err("no audio packets".into());
    }
    Ok(())
}

#[cfg(test)]
mod test {
    use super::*;

    #[test]
    fn toc_sample_counts() {
        // CELT 20 ms, one frame.
        assert_eq!(opus_packet_samples(&[0xfc]), Some(960));
        // SILK 60 ms, two equal frames → 120 ms.
        assert_eq!(opus_packet_samples(&[(3 << 3) | 1]), Some(5760));
        // CELT 2.5 ms, code 3 with 4 frames.
        assert_eq!(opus_packet_samples(&[(16 << 3) | 3, 4]), Some(480));
        // Code 3 with too many frames is invalid.
        assert_eq!(opus_packet_samples(&[(19 << 3) | 3, 63]), None);
        assert_eq!(opus_packet_samples(&[]), None);
    }
}
