cask "arcmd" do
  arch arm: "arm64", intel: "amd64"

  version "0.9.4"
  sha256 arm:   "002f125f0ad6a74074710dfd9e12d3713aa8ac28ec4dbdf159e89f66675b5aec",
         intel: "225c48c3e5dec1d5400071dfb275b7f8f6ce193b93b6f37f911c03ac37cbc02c"

  url "https://github.com/Ciao1019/ArcMD/releases/download/v#{version}/arcmd-#{version}-#{arch}.dmg"
  name "ArcMD"
  desc "Arc-inspired native Markdown editor written in Go"
  homepage "https://arcmd.wl.do/"

  livecheck do
    url :url
    strategy :github_latest
  end

  auto_updates true
  depends_on macos: :ventura

  app "ArcMD.app"
  binary "#{appdir}/ArcMD.app/Contents/MacOS/ArcMD", target: "arcmd"

  zap trash: [
    "~/Library/Application Support/ArcMD",
    "~/Library/Caches/com.cizai.arcmd",
    "~/Library/Preferences/com.cizai.arcmd.plist",
    "~/Library/Saved Application State/com.cizai.arcmd.savedState",
  ]
end
