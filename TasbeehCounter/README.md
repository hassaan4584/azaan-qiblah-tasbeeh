# TasbeehCounter

Independent Swift Package module for the Tasbeeh tab.

## Host App Integration

1. In Xcode, add this local package directory as a package dependency:
   `TasbeehCounter`
2. Link the `TasbeehCounter` product to the iOS app target.

The host app already has a conditional `TasbeehTabView`. Once the package is linked, that tab will render `TasbeehCounterView` automatically.

