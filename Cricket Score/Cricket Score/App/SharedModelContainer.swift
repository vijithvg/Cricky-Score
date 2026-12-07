//
//  SharedModelContainer.swift
//  Cricket Score
//
//  Created by Vijith V G on 07/12/26.
//


import SwiftData

public enum SharedModelContainer {
    public static let appGroupID = "group.com.vijith.cricketscore"

    public static func makeContainer() throws -> ModelContainer {
        let schema = Schema([DeliverySD.self])
        let config = ModelConfiguration(
            schema: schema,
            groupContainer: .identifier(appGroupID)
        )
        return try ModelContainer(for: schema, configurations: [config])
    }
}
