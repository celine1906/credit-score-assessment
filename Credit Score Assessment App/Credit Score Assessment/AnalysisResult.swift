//
//  Untitled.swift
//  Credit Score Assessment
//
//  Created by Regina Celine Adiwinata on 26/04/26.
//

import Foundation

enum ApprovalStatus: String, Codable {
    case approved = "Approved"
    case rejected = "Rejected"
    case pending = "Pending"
}

struct AnalysisResult: Codable {
    let userSSN: String
    let userName: String
    let month: String
    let creditScore: String
    let probabilities: [String: Double]
    var approvalStatus: ApprovalStatus = .pending
}
