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
      url "https://github.com/Ciao1019/ArcMD/releases/download/v0.9.4/arcmd-cli-0.9.4-darwin-arm64.tar.gz"
      sha256 "30e16f876f64eaa0935f4b432f2183f2f22731fc0fe5be8c256d31c13693dbd5"
    end
    on_intel do
      url "https://github.com/Ciao1019/ArcMD/releases/download/v0.9.4/arcmd-cli-0.9.4-darwin-amd64.tar.gz"
      sha256 "fa0688aa0e5bdc8038578452c1c4773b0c0f78e279d56205b7acc4ac63c5e432"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Ciao1019/ArcMD/releases/download/v0.9.4/arcmd-cli-0.9.4-linux-arm64.tar.gz"
      sha256 "bda92582b0554ae505c9540ce9d07ac64bb3ecd584d1322d035c2c7489d6c645"
    end
    on_intel do
      url "https://github.com/Ciao1019/ArcMD/releases/download/v0.9.4/arcmd-cli-0.9.4-linux-amd64.tar.gz"
      sha256 "ecd88d57bfb134f53b8e780f66c10f10ff66dd905742611fdf9f0c6bbca931e2"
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
