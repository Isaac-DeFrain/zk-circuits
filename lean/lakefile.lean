import Lake
open Lake DSL

package ZkCircuits where
  leanOptions := #[
    ⟨`autoImplicit, false⟩,
    ⟨`relaxedAutoImplicit, false⟩]

-- local clone of https://github.com/Verified-zkEVM/clean, pinned to the same toolchain
require Clean from ".." / ".." / "clean"

lean_lib ZkCircuits

@[default_target]
lean_exe «clean-export» where
  root := `Main
