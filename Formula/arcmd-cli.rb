class ArcmdCli < Formula
  desc "Standalone CLI and TUI for ArcMD spaces and Markdown documents"
  homepage "https://arcmd.wl.do/"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  on_macos do
    on_arm do
      url "https://github.com/Ciao1019/ArcMD/releases/download/v0.9.3/arcmd-cli-0.9.3-darwin-arm64.tar.gz"
      sha256 "e97f165443df4fcae03d7d84f1f8f211da21f4c2f8d19d18ba1f392fadc53bc9"
    end
    on_intel do
      url "https://github.com/Ciao1019/ArcMD/releases/download/v0.9.3/arcmd-cli-0.9.3-darwin-amd64.tar.gz"
      sha256 "114bed7e3cbf36f8f2f8948a62e0782105138c6b9d58c6010baebabf599e4945"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Ciao1019/ArcMD/releases/download/v0.9.3/arcmd-cli-0.9.3-linux-arm64.tar.gz"
      sha256 "3a2c18a10f209a40fd8d9910fd05f4e0b0b12eecd6863b122734d98733ae7849"
    end
    on_intel do
      url "https://github.com/Ciao1019/ArcMD/releases/download/v0.9.3/arcmd-cli-0.9.3-linux-amd64.tar.gz"
      sha256 "335ef713fb5dfa207a392f18cdaee23621983d456e007f108dcee5c823d61d24"
    end
  end

  def install
    bin.install "arcmd"
  end

  def caveats
    <<~EOS
      If you installed the macOS desktop app via:
        brew install --cask ciao1019/tap/arcmd
      it already links the `arcmd` command, so you do not need both.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/arcmd version")
  end
end
