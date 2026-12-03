cask "swatchy" do
  version "1.2.0"
  sha256 "5b06c7b7ddb245173d055bc38521fa61bded065987afce22fd908ce117f8fa74"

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
