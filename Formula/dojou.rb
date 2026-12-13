class Dojou < Formula
  desc "Programmable text input server"
  homepage "https://github.com/dojou-dev/dojou"
  url "https://github.com/dojou-dev/dojou/releases/download/v0.1.2/dojou_0.1.2_darwin_arm64.tar.gz"
  version "0.1.2"
  sha256 "a6422a177aaf993a6f0f36a3c900e54323b0795d2eabe28c501e48e3c2b10f1e"

  head do
    url "https://github.com/dojou-dev/dojou.git", branch: "main", using: :git
    depends_on "go" => :build
  end

  depends_on arch: :arm64
  depends_on :macos

  def install
    if build.head?
      ENV["CGO_ENABLED"] = "0"
      system "go", "build", *std_go_args, "./cmd/dojou"
    else
      bin.install "dojou"
      pkgshare.install "LICENSE", "LICENSE-Mozc"
    end
  end

  def caveats
    <<~EOS
      Install one conversion engine before starting dojou.

      For Mozc (default), run:
        brew install dojou-dev/tap/mozc-server-macos
      Follow the instructions from mozc-server-macos to start its service.

      For Karukan, run:
        brew install dojou-dev/tap/karukan-server-macos
        dojou engine use karukan
    EOS
  end

  service do
    run [opt_bin/"dojou", "serve"]
    keep_alive true
  end

  test do
    assert_match "usage: dojou serve", shell_output("#{bin}/dojou 2>&1", 2)
    assert_equal "dojou v#{version}", shell_output("#{bin}/dojou version").strip unless version.head?
  end
end
