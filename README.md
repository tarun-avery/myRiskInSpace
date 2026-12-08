# Risk in Space

A fleet conquest game for iPhone and iPad. Six original star systems contain 42 sectors linked by jump lanes.

- **Single Player** pits you against the computer, with neutral fleets in play.
- **Local Multiplayer** supports two to six people taking turns on the same device.
- **Quick Setup** places the remaining starting ships. **Continue Game** resumes the latest match, including a battle awaiting a defence or occupation.

## Run locally

Open `riskInSpace.xcodeproj` in Xcode, select the `riskInSpace` scheme and run it on an iPhone or iPad simulator. To run the rules and UI tests, use **Product → Test** or:

```sh
xcodebuild -project riskInSpace.xcodeproj -scheme riskInSpace \
  -destination 'platform=iOS Simulator,name=iPhone 17' -parallel-testing-enabled NO test
```

Use a simulator from `xcrun simctl list devices available` if that model is unavailable.

## Rules

The game adapts the classic World Domination rules and the two-player neutral-fleet variant. Deploy reinforcements, attack linked sectors using dice and make one optional fortification move between linked friendly sectors. Capture a sector to earn a card and trade sets for increasing bonuses. The in-app **Rules** explain setup, combat, cards and victory. [Parker Brothers rulebook hosted by Hasbro](https://www.hasbro.com/common/instruct/risk.pdf)
