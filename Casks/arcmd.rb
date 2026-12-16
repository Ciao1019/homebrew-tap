cask "arcmd" do
  arch arm: "arm64", intel: "amd64"

  version "0.9.3"
  sha256 arm:   "1af2e0db1e67481baecff79770d8ef3ad4ca3bc03c651aee3bb9d3c755f2329d",
         intel: "cf41413a90af78659c38355a450efd6ad79d3cd098e61e7706a37fdb8b7d28fc"

  url "https://github.com/Ciao1019/ArcMD/releases/download/v#{version}/arcmd-#{version}-#{arch}.dmg"
  name "ArcMD"
  desc "Arc-inspired native Markdown editor written in Go"
  homepage "https://arcmd.wl.do/"

  livecheck do
    url :url
    strategy :github_latest
  end

  auto_updates true
  depends_on macos: :monterey

  app "ArcMD.app"
  binary "#{appdir}/ArcMD.app/Contents/MacOS/ArcMD", target: "arcmd"

  zap trash: [
    "~/Library/Application Support/ArcMD",
    "~/Library/Caches/com.cizai.arcmd",
    "~/Library/Preferences/com.cizai.arcmd.plist",
    "~/Library/Saved Application State/com.cizai.arcmd.savedState",
  ]
end
