//
//  UserDetailView.swift
//  Credit Score Assessment
//
//  Created by Regina Celine Adiwinata on 24/04/26.
//

import SwiftUI

struct UserDetailView: View {
    let detail: CreditData
    @ObservedObject var store: AnalysisStore
    @State private var isClassifying = false
    @StateObject private var viewModel = ClassificationViewModel()

    var savedResult: AnalysisResult? {
        store.result(for: detail.SSN, month: detail.month)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {

                InfoSection(title: "Personal Info") {
                    InfoRow("Name", detail.name)
                    InfoRow("SSN", detail.SSN)
                    InfoRow("Age", "\(Int(detail.age))")
                    InfoRow("Occupation", detail.occupation)
                    InfoRow("Annual Income", detail.annualIncome.formatted(.currency(code: "USD")))
                    InfoRow("Monthly Salary", detail.monthlySalary.formatted(.currency(code: "USD")))
                }

                InfoSection(title: "Credit Profile") {
                    InfoRow("Bank Accounts", "\(Int(detail.numBankAccounts))")
                    InfoRow("Credit Cards", "\(Int(detail.numCreditCards))")
                    InfoRow("Number of Loans", "\(Int(detail.numLoans))")
                    InfoRow("Loan Types", detail.LoanType)
                    InfoRow("Interest Rate", "\(Int(detail.interestRate))%")
                    InfoRow("Credit Mix", detail.creditMix)
                    InfoRow("Outstanding Debt", detail.outstandingDebt.formatted(.currency(code: "USD")))
                    InfoRow("Credit Utilization", String(format: "%.1f%%", detail.creditUtilizationRatio))
                    InfoRow("Credit History Age", detail.creditHistoryAge)
                    InfoRow("Changed Credit Limit", String(format: "%.2f", detail.changedCreditLimit))
                    InfoRow("Credit Inquiries", "\(Int(detail.numCreditInquiries))")
                }

                InfoSection(title: "Payment Behavior") {
                    InfoRow("Payment Behaviour", detail.paymentBehaviour)
                    InfoRow("Delayed Payments", "\(Int(detail.numOfDelayedPayment))")
                    InfoRow("Delay from Due Date", "\(Int(detail.delayFromDueDate)) days")
                    InfoRow("Min Amount Paid", detail.paymentofMinAmmount)
                    InfoRow("Total EMI/month", detail.totalEMIperMonth.formatted(.currency(code: "USD")))
                    InfoRow("Amount Invested/month", detail.ammountInvestedMonthly.formatted(.currency(code: "USD")))
                    InfoRow("Monthly Balance", detail.monthlyBalance.formatted(.currency(code: "USD")))
                }

                if let result = savedResult {
                    ResultBannerView(score: result.creditScore, probabilities: result.probabilities)

                    HStack(spacing: 12) {
                        Button {
                            store.updateApproval(ssn: detail.SSN, month: detail.month, status: .approved)
                        } label: {
                            Label("Approve", systemImage: "checkmark.circle.fill")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(result.approvalStatus == .approved ? Color.green : Color.green.opacity(0.15))
                                .foregroundStyle(result.approvalStatus == .approved ? .white : .green)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .buttonStyle(.plain)

                        Button {
                            store.updateApproval(ssn: detail.SSN, month: detail.month, status: .rejected)
                        } label: {
                            Label("Reject", systemImage: "xmark.circle.fill")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(result.approvalStatus == .rejected ? Color.red : Color.red.opacity(0.15))
                                .foregroundStyle(result.approvalStatus == .rejected ? .white : .red)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal)
                }

                if savedResult == nil {
                    Button {
                        classify()
                    } label: {
                        HStack {
                            if isClassifying { ProgressView().controlSize(.small) }
                            Text(isClassifying ? "Analyzing..." : "Analyze Credit Score")
                                .font(.title3.weight(.semibold))
                        }
                    }
                    .disabled(isClassifying)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.accentColor)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
            .padding()
        }
        .navigationTitle(detail.name)
    }

    private func creditScoreLabel(_ score: Int64) -> String {
        switch score {
        case 0: return "Poor"
        case 1: return "Standard"
        case 2: return "Good"
        default: return "Unknown"
        }
    }

    private func classify() {
        isClassifying = true
        let processedData = viewModel.preprocessInput(input: detail)
        guard let result = viewModel.predict(input: processedData) else {
            isClassifying = false
            return
        }

        let probs = Dictionary(
            uniqueKeysWithValues: result.classProbability.map { (creditScoreLabel($0.key), $0.value) }
        )

        let analysisResult = AnalysisResult(
            userSSN: detail.SSN,
            userName: detail.name,
            month: detail.month,
            creditScore: creditScoreLabel(result.Credit_Score),
            probabilities: probs
        )

        store.save(result: analysisResult)
        isClassifying = false
    }
}

struct InfoSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .padding(.horizontal)
            VStack(spacing: 0) {
                content
            }
            .background(Color(NSColor.controlBackgroundColor))
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .padding(.horizontal)
        }
    }
}

struct InfoRow: View {
    let label: String
    let value: String
    
    init(_ label: String, _ value: String) {
        self.label = label
        self.value = value
    }
    
    var body: some View {
        HStack {
            Text(label).foregroundStyle(.secondary)
            Spacer()
            Text(value).fontWeight(.medium)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        Divider().padding(.leading, 16)
    }
}

struct ScoreBadge: View {
    let score: String
    var color: Color {
        switch score.lowercased() {
        case "good": return .green
        case "standard": return .orange
        case "poor": return .red
        default: return .gray
        }
    }
    var body: some View {
        Text(score)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(color.opacity(0.15))
            .foregroundStyle(color)
            .clipShape(Capsule())
    }
}

struct ResultBannerView: View {
    let score: String
    let probabilities: [String: Double]
    
    var color: Color {
        switch score.lowercased() {
        case "good": return .green
        case "standard": return .orange
        case "poor": return .red
        default: return .gray
        }
    }
    
    var body: some View {
        VStack(spacing: 8) {
            Text("Credit Score Result")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text(score)
                .font(.largeTitle.weight(.bold))
                .foregroundStyle(color)
            HStack(spacing: 16) {
                ForEach(probabilities.sorted(by: { $0.value > $1.value }), id: \.key) { key, val in
                    VStack(spacing: 2) {
                        Text(key).font(.caption).foregroundStyle(.secondary)
                        Text(String(format: "%.1f%%", val * 100)).font(.caption.weight(.semibold))
                    }
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(color.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal)
    }
}

