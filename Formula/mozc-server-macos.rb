class MozcServerMacos < Formula
  desc "Standalone Mozc conversion server"
  homepage "https://github.com/dojou-dev/mozc-server-macos"
  url "https://github.com/dojou-dev/mozc-server-macos/releases/download/mozc-83e3c2bc7dd937cdfaeefc12dffce68a1e4a58bb/mozc-server-macos-arm64.tar.gz"
  version "3.35.6354"
  revision 5
  sha256 "61e6a651f49177c6fd5c55b8c5221568778a107f38c413928cffbbfa6abb7953"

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
