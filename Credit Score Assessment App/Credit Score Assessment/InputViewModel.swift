//
//  InputViewModel.swift
//  Credit Score Assessment
//
//  Created by Regina Celine Adiwinata on 24/04/26.
//

import Foundation
import Combine

class InputViewModel: ObservableObject {
    @Published var users: [CreditData] = []
    @Published var headers: [String] = []
    @Published var rows: [[String]] = []
    @Published var fileName: String = ""
    
    func cellValue(row: [String], colIndex: Int) -> String {
        colIndex < row.count ? row[colIndex] : ""
    }
    
    func loadCSV(_ text: String, fileName: String) {
        let (parsedHeaders, parsedRows) = parseCSV(text)
        self.headers = parsedHeaders
        self.rows = parsedRows
        self.fileName = fileName
        self.users = parsedRows.compactMap { parseRowToUser($0, headers: parsedHeaders) }
    }
    
    private func parseRowToUser(_ row: [String], headers: [String]) -> CreditData? {
        func str(_ col: String) -> String {
            guard let i = headers.firstIndex(of: col), i < row.count else { return "" }
            return row[i]
        }
        func int(_ col: String) -> Int { Int(str(col)) ?? 0 }
        func dbl(_ col: String) -> Double { Double(str(col)) ?? 0.0 }
        
        return CreditData(
            customerID: str("Customer_ID"),
            month: str("Month"),
            name: str("Name"),
            SSN: str("SSN"),
            age: dbl("Age"),
            annualIncome: dbl("Annual_Income"),
            monthlySalary: dbl("Monthly_Inhand_Salary"),
            numBankAccounts: dbl("Num_Bank_Accounts"),
            numCreditCards: dbl("Num_Credit_Card"),
            numLoans: dbl("Num_of_Loan"),
            interestRate: dbl("Interest_Rate"),
            occupation: str("Occupation"),
            LoanType: str("Type_of_Loan"),
            delayFromDueDate: dbl("Delay_from_due_date"),
            numOfDelayedPayment: dbl("Num_of_Delayed_Payment"),
            changedCreditLimit: dbl("Changed_Credit_Limit"),
            numCreditInquiries: dbl("Num_Credit_Inquiries"),
            creditMix: str("Credit_Mix"),
            outstandingDebt: dbl("Outstanding_Debt"),
            creditUtilizationRatio: dbl("Credit_Utilization_Ratio"),
            creditHistoryAge: str("Credit_History_Age"),
            paymentofMinAmmount: str("Payment_of_Min_Amount"),
            totalEMIperMonth: dbl("Total_EMI_per_month"),
            ammountInvestedMonthly: dbl("Amount_invested_monthly"),
            monthlyBalance: dbl("Monthly_Balance"),
            paymentBehaviour: str("Payment_Behaviour"),
        )
    }
    
    func parseCSV(_ text: String) -> (headers: [String], rows: [[String]]) {
        let lines = text.components(separatedBy: .newlines)
            .filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
        guard !lines.isEmpty else { return ([], []) }

        let headers = parseLine(lines[0])
        let rows = lines.dropFirst().map { parseLine($0) }
        return (headers, rows)
    }

    func parseLine(_ line: String) -> [String] {
        var result: [String] = []
        var current = ""
        var inQuotes = false

        for char in line {
            switch char {
            case "\"":
                inQuotes.toggle()
            case "," where !inQuotes:
                result.append(current.trimmingCharacters(in: .whitespaces))
                current = ""
            default:
                current.append(char)
            }
        }
        result.append(current.trimmingCharacters(in: .whitespaces))
        return result
    }
}
