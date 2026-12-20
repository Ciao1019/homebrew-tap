cask "arcmd" do
  arch arm: "arm64", intel: "amd64"

  version "0.9.5"
  sha256 arm:   "ade61615af4916dbd356ee16ddffd217c35a49f1ff1e29a758e409c638219e0c",
         intel: "6f0646f311b893b61373835d7daab76e5015027e9a396ce64110f19d683e5ffe"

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
