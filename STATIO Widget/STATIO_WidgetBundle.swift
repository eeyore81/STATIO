//
//  STATIO_WidgetBundle.swift
//  STATIO Widget
//
//  Created by margarine on 6/14/26.
//

import WidgetKit
import SwiftUI

@main
struct STATIO_WidgetBundle: WidgetBundle {
    var body: some Widget {
        STATIO_Widget()
        STATIO_WidgetControl()
        STATIO_WidgetLiveActivity()
    }
}
