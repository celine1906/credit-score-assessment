//
//  DataModel.swift
//  Credit Score Assessment
//
//  Created by Regina Celine Adiwinata on 23/04/26.
//

import Foundation

struct CreditData: Identifiable {
    let id: UUID = UUID()
    let customerID: String
    let month: String
    let name: String
    let SSN: String
    let age: Double
    let annualIncome: Double
    let monthlySalary: Double
    let numBankAccounts: Double
    let numCreditCards: Double
    let numLoans: Double
    let interestRate: Double
    let occupation: String
    let LoanType: String
    let delayFromDueDate: Double
    let numOfDelayedPayment: Double
    let changedCreditLimit: Double
    let numCreditInquiries: Double
    let creditMix: String
    let outstandingDebt: Double
    let creditUtilizationRatio: Double
    let creditHistoryAge: String
    let paymentofMinAmmount: String
    let totalEMIperMonth: Double
    let ammountInvestedMonthly: Double
    let monthlyBalance: Double
    let paymentBehaviour: String
}
