class MozcServerMacos < Formula
  desc "Standalone Mozc conversion server"
  homepage "https://github.com/dojou-dev/mozc-server-macos"
  url "https://github.com/dojou-dev/mozc-server-macos/releases/download/mozc-ab464869f9730206a0d79a38490f25a7bc4d727f/mozc-server-macos-arm64.tar.gz"
  version "3.35.6354"
  revision 3
  sha256 "8a45ce14726e0d6ed40d620b6ba9969d9a30f32cca755da942c3a295ae95ed1d"

  depends_on arch: :arm64
  depends_on :macos

  def install
    template = "org.mozc.inputmethod.Japanese.Converter.plist.in"
    executable = opt_prefix/"MozcConverter.app/Contents/MacOS/MozcConverter"
    inreplace template, "__MOZC_CONVERTER_EXECUTABLE__", executable.to_s
    prefix.install "MozcConverter.app", "licenses", "build-info.txt", "upstream-sha.txt"
    prefix.install template => "org.mozc.inputmethod.Japanese.Converter.plist"
  end

  service do
    name macos: "org.mozc.inputmethod.Japanese.Converter"
  end

  def caveats
    <<~EOS
      MozcConverter.app is ad-hoc signed and has no Apple notarization.
      Before starting the service after installing or upgrading, run:

        xattr -dr com.apple.quarantine "#{opt_prefix}/MozcConverter.app"

      Then start with brew services as your login user.
    EOS
  end
end
