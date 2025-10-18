//
//  Collection+SafeSubscript.swift
//  GlanceApp
//
//  Created by Roy Dimapilis on 10/18/25.
//

import Foundation

extension Collection {
    // Safely access an element at the given index
    subscript(safe index: Index) -> Element? {
        return indices.contains(index) ? self[index] : nil
    }
}

