cask "tint" do
  version "1.0.0"
  sha256 "42acc6bc0c8afd040ec2ab3a9d5a9c54ab2a1e4d8619b6675700c2dbbc98808e"

  url "https://github.com/tanishenigma/tint/releases/download/v#{version}/Tint.zip"
  name "Tint"
  desc "Menu bar color picker that copies HEX, RGB, HSL and more"
  homepage "https://github.com/tanishenigma/tint"

  depends_on macos: ">= :ventura"

  app "Tint.app"

  # App is ad-hoc signed (not notarized); clear quarantine so it opens without a Gatekeeper prompt.
  postflight do
    system_command "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "#{appdir}/Tint.app"]
  end

  zap trash: "~/Library/Preferences/org.local.tint.plist"
end
