# QiblaFinder

Independent Swift Package module for the Qibla finder tab.

## Host App Integration

1. In Xcode, add this local package directory as a package dependency:
   `QiblaFinder`
2. Link the `QiblaFinder` product to the iOS app target.
3. Add `NSLocationWhenInUseUsageDescription` on the iOS app target.

Camera access is optional. Only add `NSCameraUsageDescription` if the host app enables
`requiresCameraPermission` for a camera-backed Qibla experience.

The host app already has a conditional `QiblaDirectionTabView`. Once the package is linked, that tab will render `QiblaFinderView` automatically.

