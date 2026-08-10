//
//  NyotaName.swift
//  NyotaClassifier
//
//  Created by Letícia Oliveira on 06/08/26.
//

import Foundation

enum NyotaName: String, CaseIterable, Equatable, Sendable {
    case childhoodgrowingupbyyourway
    case dreamgrowingupbyyourway
    case feelinggrowingupbyyourway
    case flytoyourownmountaingrowingupbyyourway
    case friendsgrowingupbyyourway
    case growingupgrowingupbyyourway
    case hiddenlovegrowingupbyyourway
    case higrowingupbyyourway
    case intomyheartgrowingupbyyourway
    case lovecomeswiththewind
    case poemgrowingupbyyourway
    case roadgrowingupbyyourway
    case thinkinggrowingupbyyourway
    case timegrowingupbyyourway

    var displayName: String {
        switch self {
        case .childhoodgrowingupbyyourway: "Growing Up By Your Way Series, 'Childhood' Figure"
        case .dreamgrowingupbyyourway: "Growing Up By Your Way Series, 'Dream' Figure"
        case .feelinggrowingupbyyourway: "Growing Up By Your Way Series, 'Feeling' Figure"
        case .flytoyourownmountaingrowingupbyyourway: "Growing Up By Your Way Series, 'Fly To Your Own Mountain' Figure"
        case .friendsgrowingupbyyourway: "Growing Up By Your Way Series, 'Friends' Figure"
        case .growingupgrowingupbyyourway: "Growing Up By Your Way Series, 'Growing Up' Figure"
        case .hiddenlovegrowingupbyyourway: "Growing Up By Your Way Series, 'Hidden Love' Figure"
        case .higrowingupbyyourway: "Growing Up By Your Way Series, 'Hi' Figure"
        case .intomyheartgrowingupbyyourway: "Growing Up By Your Way Series, 'Into My Heart' Figure"
        case .lovecomeswiththewind: "'Love Comes With The Wind' Figure"
        case .poemgrowingupbyyourway: "Growing Up By Your Way Series, 'Poem' Figure"
        case .roadgrowingupbyyourway: "Growing Up By Your Way Series, 'Road' Figure"
        case .thinkinggrowingupbyyourway: "Growing Up By Your Way Series, 'Thinking' Figure"
        case .timegrowingupbyyourway: "Growing Up By Your Way Series, 'Time' Figure"
        }
    }
}
