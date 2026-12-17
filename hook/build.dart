import 'package:hooks/hooks.dart';
import 'package:native_toolchain_rust/native_toolchain_rust.dart';

/// Builds `native/` (yfmp_core: download remuxing and tag writing) for the
/// platform being built. Needs rustup; the toolchain is pinned in
/// `native/rust-toolchain.toml`.
void main(List<String> args) async {
  await build(args, (input, output) async {
    await const RustBuilder(assetName: 'engine/native/yfmp_core.dart').run(input: input, output: output);
  });
}
