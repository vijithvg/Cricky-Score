//
//  CricketScoreWidgetBundle.swift
//  CricketScoreWidget
//
//  Created by Vijith V G on 07/12/26.
//

import WidgetKit
import SwiftUI

@main
struct CricketScoreWidgetBundle: WidgetBundle {
    var body: some Widget {
        CricketScoreWidget()
        CricketScoreWidgetLiveActivity()
    }
}
