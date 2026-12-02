cask "swatchy" do
  version "1.1.0"
  sha256 "7dd372f9514a48653fbc50eefb44c7ed7c9826f59f2f95a9c74770d02c09bb8b"

  url "https://github.com/tanishenigma/swatchy/releases/download/v#{version}/Swatchy.zip"
  name "Swatchy"
  desc "Menu bar color picker that copies HEX, RGB, HSL and more"
  homepage "https://github.com/tanishenigma/swatchy"

  depends_on macos: ">= :ventura"

  app "Swatchy.app"

  # App is ad-hoc signed (not notarized); clear quarantine so it opens without a Gatekeeper prompt.
  postflight do
    system_command "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "#{appdir}/Swatchy.app"]
  end

  zap trash: "~/Library/Preferences/org.local.swatchy.plist"
end
