class MozcServerMacos < Formula
  desc "Standalone Mozc conversion server"
  homepage "https://github.com/dojou-dev/mozc-server-macos"
  url "https://github.com/dojou-dev/mozc-server-macos/releases/download/mozc-777d74052f210f307ebab08d7ae052cdba36da19/mozc-server-macos-arm64.tar.gz"
  version "3.35.6354"
  revision 1
  sha256 "232691202375f768d9fa280bb455e2a47fbc5780799c4ab65d2fb9595634b2df"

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
