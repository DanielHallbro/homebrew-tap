# homebrew-tap

Homebrew tap for [Frågekampen](https://github.com/DanielHallbro/fragekampen), a family quiz game for the TV with phones as buzzers.

## Install

    brew tap danielhallbro/tap
    brew trust --formula danielhallbro/tap/fragekampen
    brew install fragekampen

Recent Homebrew versions only load formulas from third-party taps you have trusted. `brew trust --formula` trusts just this one formula, not everything in the tap.

It needs Node 22 or later and uses the one you already have (for example node@24), so your Node is never replaced. If you have none, install one with `brew install node`.

## Play

    fragekampen

The TV view opens in your browser at http://localhost:3000/tv. Show it on the TV, and scan the QR codes with the phones. The computer and all phones must be on the same wifi. Quit with Ctrl+C.

The game, the history and your own questions are saved in `~/Frågekampen`.

## Update

    brew update && brew upgrade fragekampen

## Source of truth

`Formula/fragekampen.rb` is a copy of [packaging/homebrew/fragekampen.rb](https://github.com/DanielHallbro/fragekampen/blob/main/packaging/homebrew/fragekampen.rb) in the main repo. Change it there first and keep the two in sync.
