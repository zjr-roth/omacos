# Homebrew formula for omacos.
#
# This lives in a SEPARATE repo that MUST be named `homebrew-omacos`
# for `brew tap zjr-roth/omacos` to resolve. See docs/PUBLISHING.md.
class Omacos < Formula
  desc "Opinionated, keyboard-driven macOS development environment"
  homepage "https://github.com/zjr-roth/omacos"
  url "https://github.com/zjr-roth/omacos/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "261a6bc89af5044f3e72a977049d151cb7d70ce1880d85d642f5731a5d32b35b"
  license "MIT"
  head "https://github.com/zjr-roth/omacos.git", branch: "master"

  depends_on :macos

  def install
    libexec.install Dir["*"]
    (bin/"omacos").write <<~SH
      #!/bin/bash
      export OMACOS_ROOT="#{libexec}"
      exec "#{libexec}/bin/omacos" "$@"
    SH
    chmod 0755, bin/"omacos"
  end

  def caveats
    <<~EOS
      omacos is installed but has not configured anything yet.

      Run the bootstrap:
        omacos install

      Then open AeroSpace from Applications and grant Accessibility
      permission in System Settings > Privacy & Security > Accessibility.
    EOS
  end

  test do
    assert_match "omacos", shell_output("#{bin}/omacos version")
  end
end
