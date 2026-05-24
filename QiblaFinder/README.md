# QiblaFinder

Independent Swift Package module for the Qibla finder tab.

## Host App Integration

1. In Xcode, add this local package directory as a package dependency:
   `QiblaFinder`
2. Link the `QiblaFinder` product to the iOS app target.
3. Add these generated Info.plist keys on the iOS app target:
   - `NSLocationWhenInUseUsageDescription`
   - `NSCameraUsageDescription`

The host app already has a conditional `QiblaDirectionTabView`. Once the package is linked, that tab will render `QiblaFinderView` automatically.

