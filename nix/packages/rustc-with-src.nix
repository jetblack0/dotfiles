# ----------------------------------------------------------------------------
# rustc with the standard library source, which rust-analyzer reads to complete
# std. It sits in the sysroot instead of RUST_SRC_PATH, which would override the
# source of a dev shell with its own toolchain.
# ----------------------------------------------------------------------------
{
  rustc,
  rustPlatform,
  symlinkJoin,
}:

rustc.override {
  sysroot = symlinkJoin {
    name = "rust-sysroot-${rustc.version}";
    paths = [ rustc.unwrapped ];
    postBuild = ''
      mkdir -p "$out/lib/rustlib/src/rust"
      ln -s ${rustPlatform.rustLibSrc} "$out/lib/rustlib/src/rust/library"
    '';
  };
}
