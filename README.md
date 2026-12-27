# Kilat

An iPhone launcher in the spirit of [Bloodline](https://github.com/saeedvaziry/bloodline): open it, type a few letters, press Go. Prototype.

- Apps: ranked by how well the text matches, how often you open them, and what you picked for that text before.
- Sums: `12*(3+4)/5`, `50+10%`. Go copies the answer.
- Web: `g` Google, `w` Wikipedia, `yt` YouTube, `gh` GitHub, `m` Maps, `as` App Store, then a space and the words.
- Emoji: `em blood`. Go copies it.

## Put it on an iPhone

    xcodegen && open Kilat.xcodeproj

Choose the iPhone and press Run. Then Settings > Action Button, and pick Kilat under Controls.

## Limits of iOS

- There is no list of installed apps. Kilat knows the ones in `Engine/Catalog.swift`; others are added in the app, by link or by a shortcut.
- iOS 27.3 answers "is it installed?" for 25 schemes. The other apps show until opening one fails.
- `app-prefs:` (Settings) and some links of Apple's apps are undocumented, so review them before an App Store release.

## License

[MIT](LICENSE)
