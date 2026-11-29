# Sval for iPhone: rules for contributors

`README.md` covers building, testing and releasing the app. This file holds
the rules the app's code follows.

## Use Apple's controls

- **Start from Apple's standard way.** Before building any interaction,
  control or layout, name the Apple API that does the job, looking in
  SwiftUI before UIKit. Use that API even when the API needs tweaks. Check
  the SDK's `.swiftinterface` for what the API offers. A reorderable grid is
  a `UICollectionView` with its drag and drop delegates, and a context menu
  is `UIContextMenuInteraction`.
- **Custom code covers only what no Apple API can do**, and a comment names
  what the native API lacks. The rule holds for behavior as much as for
  looks.
- **Bars are the navigation bar and the `.bottomBar` toolbar,** so every
  bar button is the same size. Only a single large call to action,
  such as an empty state's New Tab, uses `.large` or `.extraLarge`, and
  every other button keeps the default size.
- **Buttons never set their own font.** Lists, forms and controls use the
  system text styles, and Outfit is only for titles and brand marks.
- **The app has one accent color,** the `AccentColor` asset, and no button
  sets a tint of its own.
