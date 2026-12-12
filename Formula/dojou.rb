class Dojou < Formula
  desc "Programmable text input server"
  homepage "https://github.com/dojou-dev/dojou"

  head do
    url "https://github.com/dojou-dev/dojou.git", branch: "main", using: :git
    depends_on "go" => :build
  end

  depends_on arch: :arm64
  depends_on :macos
  depends_on "dojou-dev/tap/mozc-server-macos"

  def install
    if build.head?
      ENV["CGO_ENABLED"] = "0"
      system "go", "build", *std_go_args, "./cmd/dojou"
    else
      bin.install "dojou"
      pkgshare.install "LICENSE", "LICENSE-Mozc"
    end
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
