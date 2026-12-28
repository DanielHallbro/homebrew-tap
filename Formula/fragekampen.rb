# Homebrew formula for Frågekampen. The source of truth is packaging/homebrew/fragekampen.rb in
# DanielHallbro/fragekampen; keep this copy in sync with it. See packaging/homebrew/README.md there for how to
# update url and sha256 for each release.
class Fragekampen < Formula
  desc "Family quiz game for the TV with phones as buzzers"
  homepage "https://github.com/DanielHallbro/fragekampen"
  url "https://github.com/DanielHallbro/fragekampen/archive/refs/tags/v1.0.1.tar.gz"
  sha256 "99e77af8a6392acc13004146eb0c45cc3604aedb90c9a425ca72dd53960fa0a9"
  license "MIT"

  # The game needs Node 22 or later and has no npm dependencies. Plain "node" rather than "node@22": versioned
  # node formulae are deprecated and then disabled once that Node line reaches end of life (22 does in April 2027),
  # while "node" always exists. CI also tests on the newest Node.
  depends_on "node"

  def install
    # The game, the bank and the web pages, read-only in the Cellar. Not the dev-only parts.
    libexec.install Dir["*"] - %w[test tools packaging docs dist]
    (bin/"fragekampen").write <<~SH
      #!/bin/bash
      # The Cellar is read-only, so the game, the history and your own questions are saved in ~/Frågekampen,
      # the same folder as the downloadable app uses. Set FRAGEKAMPEN_HOME to use another folder.
      export FRAGEKAMPEN_HOME="${FRAGEKAMPEN_HOME:-$HOME/Frågekampen}"
      NODE="#{Formula["node"].opt_bin}/node"
      # Keep the Mac's screen awake while the game runs.
      if [ -x /usr/bin/caffeinate ]; then
        exec /usr/bin/caffeinate -dims "$NODE" "#{libexec}/server.js" "$@"
      fi
      exec "$NODE" "#{libexec}/server.js" "$@"
    SH
  end

  def caveats
    <<~EOS
      Start the game with:
        fragekampen
      The TV view opens in your browser (http://localhost:3000/tv). Show it on the TV in full screen,
      and scan the QR codes with the phones. The computer and all phones must be on the same wifi.
      Allow incoming connections if the firewall asks. Quit with Ctrl+C.

      The game and your own questions are saved in ~/Frågekampen.
    EOS
  end

  test do
    output = shell_output("#{bin}/fragekampen --check")
    assert_match(/^OK: \d+ frågor i banken/, output)
    # --check writes nothing, not even the data folder.
    refute_path_exists testpath/"Frågekampen"
  end
end
