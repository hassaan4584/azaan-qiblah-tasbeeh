//
//  AzaanTimerBundle.swift
//  AzaanTimer
//
//  Created by Hassaan Fayyaz Ahmed on 23.06.26.
//

import WidgetKit
import SwiftUI

@main
struct AzaanTimerBundle: WidgetBundle {
    var body: some Widget {
        AzaanTimer()
        AzaanTimerControl()
        AzaanTimerLiveActivity()
    }
}
