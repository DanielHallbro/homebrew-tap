# Homebrew formula for Frågekampen. The source of truth is packaging/homebrew/fragekampen.rb in
# DanielHallbro/fragekampen; keep this copy in sync with it. See packaging/homebrew/README.md there for how to
# update url and sha256 for each release.
class Fragekampen < Formula
  desc "Family quiz game for the TV with phones as buzzers"
  homepage "https://github.com/DanielHallbro/fragekampen"
  url "https://github.com/DanielHallbro/fragekampen/archive/refs/tags/v1.1.0.tar.gz"
  sha256 "1a71559411e49eb4d3dae1d2eb671cd8a6d492da646696deed5259e13ee45bfa"
  license "MIT"

  # The game needs Node 22 or later and has no npm dependencies. There is deliberately no `depends_on "node"`:
  # it would install Homebrew's newest node even when a fine Node (say node@24, or one from nvm) is already there,
  # and installing it unlinks a linked node@22/node@24. Instead bin/fragekampen looks for a Node >= 22 when it starts
  # and says how to get one if there is none. CI tests on Node 22 and the newest Node.

  def install
    # The game, the bank and the web pages, read-only in the Cellar. Not the dev-only parts.
    libexec.install Dir["*"] - %w[test tools packaging docs dist]
    (bin/"fragekampen").write <<~SH
      #!/bin/bash
      # The Cellar is read-only, so the game, the history and your own questions are saved in ~/Frågekampen,
      # the same folder as the downloadable app uses. Set FRAGEKAMPEN_HOME to use another folder.
      export FRAGEKAMPEN_HOME="${FRAGEKAMPEN_HOME:-$HOME/Frågekampen}"
      # Node 22 or later: first the node on PATH, then any Node that Homebrew has installed (node, node@24, ...).
      NODE=""
      for cand in "$(command -v node)" "#{HOMEBREW_PREFIX}"/opt/node/bin/node "#{HOMEBREW_PREFIX}"/opt/node@*/bin/node; do
        [ -n "$cand" ] && [ -x "$cand" ] || continue
        major="$("$cand" -p 'process.versions.node.split(".")[0]' 2>/dev/null)"
        if [ "$major" -ge 22 ] 2>/dev/null; then NODE="$cand"; break; fi
      done
      if [ -z "$NODE" ]; then
        echo "Frågekampen needs Node 22 or later, and none was found." >&2
        echo "Install it with: brew install node   (or brew install node@24)" >&2
        exit 1
      fi
      # Keep the Mac's screen awake while the game runs.
      if [ -x /usr/bin/caffeinate ]; then
        exec /usr/bin/caffeinate -dims "$NODE" "#{libexec}/server.js" "$@"
      fi
      exec "$NODE" "#{libexec}/server.js" "$@"
    SH
  end

  def caveats
    <<~EOS
      Frågekampen needs Node 22 or later. It uses the node you already have if it is new enough;
      otherwise install one with: brew install node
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
