class ArcmdCli < Formula
  desc "Standalone CLI and TUI for ArcMD spaces and Markdown documents"
  homepage "https://arcmd.wl.do/"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  on_macos do
    depends_on macos: :ventura

    on_arm do
      url "https://github.com/Ciao1019/ArcMD/releases/download/v0.9.5/arcmd-cli-0.9.5-darwin-arm64.tar.gz"
      sha256 "439bc65007ae55ce14ce96f7e77431711bba9958cc4e6915f898896ded72a464"
    end
    on_intel do
      url "https://github.com/Ciao1019/ArcMD/releases/download/v0.9.5/arcmd-cli-0.9.5-darwin-amd64.tar.gz"
      sha256 "75009c4c83a8c91b16e8e83d630330c40dacb970f0c560f7d0046802a6c00652"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Ciao1019/ArcMD/releases/download/v0.9.5/arcmd-cli-0.9.5-linux-arm64.tar.gz"
      sha256 "74e623f1f0a6ca6c93cf84dc40987f1ae3ab7bf998ec96912c06aaa78eb6c50a"
    end
    on_intel do
      url "https://github.com/Ciao1019/ArcMD/releases/download/v0.9.5/arcmd-cli-0.9.5-linux-amd64.tar.gz"
      sha256 "5476387e38b5b4a3ef267306dee2cfdbaf8dbed103bf3a244a7cdf8ce9c3388a"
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
