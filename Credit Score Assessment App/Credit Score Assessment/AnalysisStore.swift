//
//  AnalysisStore.swift
//  Credit Score Assessment
//
//  Created by Regina Celine Adiwinata on 26/04/26.
//

import Foundation
import Combine

class AnalysisStore: ObservableObject {
    @Published var results: [String: AnalysisResult] = [:] // key: SSN+month
    
    private let saveKey = "analysis_results"
    
    init() { load() }
    
    func key(ssn: String, month: String) -> String { "\(ssn)_\(month)" }
    
    func save(result: AnalysisResult) {
        results[key(ssn: result.userSSN, month: result.month)] = result
        persist()
    }
    
    func updateApproval(ssn: String, month: String, status: ApprovalStatus) {
        let k = key(ssn: ssn, month: month)
        results[k]?.approvalStatus = status
        persist()
    }
    
    func result(for ssn: String, month: String) -> AnalysisResult? {
        results[key(ssn: ssn, month: month)]
    }
    
    func clearAll() {
        results = [:]
        UserDefaults.standard.removeObject(forKey: saveKey)
    }
    
    private func persist() {
        if let encoded = try? JSONEncoder().encode(results) {
            UserDefaults.standard.set(encoded, forKey: saveKey)
        }
    }
    
    private func load() {
        guard let data = UserDefaults.standard.data(forKey: saveKey),
              let decoded = try? JSONDecoder().decode([String: AnalysisResult].self, from: data)
        else { return }
        results = decoded
    }
}
