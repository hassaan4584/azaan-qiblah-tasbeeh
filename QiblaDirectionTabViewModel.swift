//
//  QiblaDirectionTabViewModel.swift
//  AzaanQiblaTasbeeh
//
//  Created by Hassaan Fayyaz Ahmed on 20.05.26.
//

import Foundation
import Observation

#if canImport(QiblaFinder)
import QiblaFinder
#endif

@MainActor
@Observable
final class QiblaDirectionTabViewModel {
    let navigationTitle = "Qibla Direction"
    let introTitle = "Find Qibla Direction"
    let findButtonTitle = "Find Direction"
    let systemImage = "location.north.line"
    let unavailableTitle = "QiblaFinder Package"
    let unavailableMessage = "Add the local QiblaFinder Swift package to this app target to enable the independent Qibla module."
    let introMessage = "The finder uses your current location and compass heading to point toward the Kaaba. Camera access can be used later for an augmented direction overlay."

    #if canImport(QiblaFinder)
    var configuration: QiblaFinderConfiguration {
        QiblaFinderConfiguration(
            navigationTitle: navigationTitle,
            introTitle: introTitle,
            introMessage: introMessage,
            findButtonTitle: findButtonTitle,
            requiresCameraPermission: true
        )
    }
    #endif
}
