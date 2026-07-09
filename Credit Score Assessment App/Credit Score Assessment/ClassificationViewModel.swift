//
//  Classification.swift
//  Credit Score Assessment
//
//  Created by Regina Celine Adiwinata on 24/04/26.
//

import CoreML
import Combine

class ClassificationViewModel: ObservableObject {
    
    func creditMixValue(creditMix: String) -> Double {
        switch creditMix {
        case "Good":
            return 2
        case "Standard":
            return 1
        case "Poor":
            return 0
        default:
            return 0
        }
    }
    
    func paymentMinAmountValue(paymentMinAmount: String) -> Double {
        switch paymentMinAmount {
        case "Yes":
            return 1
        case "No":
            return 0
        default:
            return 0
        }
    }
    
    func occupationEncoding(for occupation: String) -> (
        lawyer: Double, architect: Double, engineer: Double,
        scientist: Double, mechanic: Double, accountant: Double,
        developer: Double, mediaManager: Double, teacher: Double,
        doctor: Double, entrepreneur: Double, journalist: Double,
        manager: Double, musician: Double, writer: Double
    ) {
        let occ = occupation.lowercased()
        return (
            lawyer:       occ == "lawyer"        ? 1 : 0,
            architect:    occ == "architect"     ? 1 : 0,
            engineer:     occ == "engineer"      ? 1 : 0,
            scientist:    occ == "scientist"     ? 1 : 0,
            mechanic:     occ == "mechanic"      ? 1 : 0,
            accountant:   occ == "accountant"    ? 1 : 0,
            developer:    occ == "developer"     ? 1 : 0,
            mediaManager: occ == "media_manager" ? 1 : 0,
            teacher:      occ == "teacher"       ? 1 : 0,
            doctor:       occ == "doctor"        ? 1 : 0,
            entrepreneur: occ == "entrepreneur"  ? 1 : 0,
            journalist:   occ == "journalist"    ? 1 : 0,
            manager:      occ == "manager"       ? 1 : 0,
            musician:     occ == "musician"      ? 1 : 0,
            writer:       occ == "writer"        ? 1 : 0
        )
    }
    
    func loanEncoding(for loans: String) -> (
        autoLoan: Double, creditBuilderLoan: Double, debtConsolidationLoan: Double,
        homeEquityLoan: Double, mortgageLoan: Double, notSpecified: Double,
        paydayLoan: Double, personalLoan: Double, studentLoan: Double
    ) {
        let lower = loans.lowercased()
        return (
            autoLoan:             lower.contains("auto loan")              ? 1 : 0,
            creditBuilderLoan:    lower.contains("credit-builder loan")    ? 1 : 0,
            debtConsolidationLoan: lower.contains("debt consolidation loan") ? 1 : 0,
            homeEquityLoan:       lower.contains("home equity loan")       ? 1 : 0,
            mortgageLoan:         lower.contains("mortgage loan")          ? 1 : 0,
            notSpecified:         lower.contains("not specified")          ? 1 : 0,
            paydayLoan:           lower.contains("payday loan")            ? 1 : 0,
            personalLoan:         lower.contains("personal loan")          ? 1 : 0,
            studentLoan:          lower.contains("student loan")           ? 1 : 0
        )
    }
    
    func creditHistoryAgeEncoding(for age: String) -> Double {
        let lower = age.lowercased()
        
        let years = lower.components(separatedBy: "years").first
            .flatMap { Double($0.trimmingCharacters(in: .whitespaces)) } ?? 0
        
        let months: Double
        if let monthPart = lower.components(separatedBy: "and").last,
           let monthStr = monthPart.components(separatedBy: "months").first {
            months = Double(monthStr.trimmingCharacters(in: .whitespaces)) ?? 0
        } else {
            months = 0
        }
        
        return years + (months / 12)
    }
    
    func paymentBehaviourEncoding(for behaviour: String) -> (spendingLevel: Double, paymentSize: Double) {
        let lower = behaviour.lowercased()
        
        let spendingLevel: Double = lower.contains("high_spent") ? 1 : 0
        
        let paymentSize: Double
        if lower.contains("large_value") {
            paymentSize = 2
        } else if lower.contains("medium_value") {
            paymentSize = 1
        } else {
            paymentSize = 0
        }
        
        return (spendingLevel: spendingLevel, paymentSize: paymentSize)
    }
    
    func preprocessInput(input: CreditData) -> InputData {
        let creditMix = creditMixValue(creditMix: input.creditMix)
        let paymentMinAmount = paymentMinAmountValue(paymentMinAmount: input.paymentofMinAmmount)
        let occupation = occupationEncoding(for: input.occupation)
        let loanType = loanEncoding(for: input.LoanType)
        let creditHistoryAge = creditHistoryAgeEncoding(for: input.creditHistoryAge)
        let paymentBehaviour = paymentBehaviourEncoding(for: input.paymentBehaviour)
        
        return InputData(
            age: input.age,
            annualIncome: input.annualIncome,
            monthlySalary: input.monthlySalary,
            numBankAccounts: input.numBankAccounts,
            numCreditCards: input.numCreditCards,
            numLoans: input.numLoans,
            interestRate: input.interestRate,
            delayFromDueDate: input.delayFromDueDate,
            numOfDelayedPayment: input.numOfDelayedPayment,
            changedCreditLimit: input.changedCreditLimit,
            numCreditInquiries: input.numCreditInquiries,
            creditMix: creditMix,
            outstandingDebt: input.outstandingDebt,
            creditUtilizationRatio: input.creditUtilizationRatio,
            creditHistoryAge: creditHistoryAge,
            paymentofMinAmmount: paymentMinAmount,
            totalEMIperMonth: input.totalEMIperMonth,
            ammountInvestedMonthly: input.ammountInvestedMonthly,
            monthlyBalance: input.monthlyBalance,
            autoLoan: loanType.autoLoan,
            creditBuilderLoan: loanType.creditBuilderLoan,
            debtConsolidationLoan: loanType.debtConsolidationLoan,
            homeEquityLoan: loanType.homeEquityLoan,
            mortageLoan: loanType.mortgageLoan,
            notSpecified: loanType.notSpecified,
            paydayLoan: loanType.paydayLoan,
            personalLoan: loanType.personalLoan,
            studentLoan: loanType.studentLoan,
            spendingLevel: paymentBehaviour.spendingLevel,
            paymentSize: paymentBehaviour.paymentSize,
            occupationLawyer: occupation.lawyer,
            occupationArchitect: occupation.architect,
            occupationEngineer: occupation.engineer,
            occupationScientist: occupation.scientist,
            occupationMechanic: occupation.mechanic,
            occupationAccountant: occupation.accountant,
            occupationDeveloper: occupation.developer,
            occupationMediaManager: occupation.mediaManager,
            occupationTeacher: occupation.teacher,
            occupationDoctor: occupation.doctor,
            occupationEntrepreneur: occupation.entrepreneur,
            occupationJournalist: occupation.journalist,
            occupationManager: occupation.manager,
            occupationMucisian: occupation.musician,
            occupationWriter: occupation.writer
        )
    }
    
    func predict(input: InputData) -> credit_score_modelOutput? {
        do {
            let config = MLModelConfiguration()
            let model = try credit_score_model(configuration: config)
         
            // Perform prediction
            let output = try model.prediction(
                Age: input.age,
                Annual_Income: input.annualIncome,
                Monthly_Inhand_Salary: input.monthlySalary,
                Num_Bank_Accounts: input.numBankAccounts,
                Num_Credit_Card: input.numCreditCards,
                Interest_Rate: input.interestRate,
                Num_of_Loan: input.numLoans,
                Auto_Loan: input.autoLoan,
                Credit_Builder_Loan: input.creditHistoryAge,
                Debt_Consolidation_Loan: input.debtConsolidationLoan,
                Home_Equity_Loan: input.homeEquityLoan,
                Mortgage_Loan: input.mortageLoan,
                Not_Specified: input.notSpecified,
                Payday_Loan: input.paydayLoan,
                Personal_Loan: input.personalLoan,
                Student_Loan: input.studentLoan,
                Delay_from_due_date: input.delayFromDueDate,
                Num_of_Delayed_Payment: input.numOfDelayedPayment,
                Changed_Credit_Limit: input.changedCreditLimit,
                Num_Credit_Inquiries: input.numCreditInquiries,
                Credit_Mix: input.creditMix,
                Outstanding_Debt: input.outstandingDebt,
                Credit_Utilization_Ratio: input.creditUtilizationRatio,
                Credit_History_Age: input.creditHistoryAge,
                Payment_of_Min_Amount: input.paymentofMinAmmount,
                Total_EMI_per_month: input.totalEMIperMonth,
                Amount_invested_monthly: input.ammountInvestedMonthly,
                Monthly_Balance: input.monthlyBalance,
                Spending_Level: input.spendingLevel,
                Payment_Size: input.paymentSize,
                Occupation_Lawyer: input.occupationLawyer,
                Occupation_Architect: input.occupationArchitect,
                Occupation_Engineer: input.occupationEngineer,
                Occupation_Scientist: input.occupationScientist,
                Occupation_Mechanic: input.occupationMechanic,
                Occupation_Accountant: input.occupationAccountant,
                Occupation_Developer: input.occupationDeveloper,
                Occupation_Media_Manager: input.occupationMediaManager,
                Occupation_Teacher: input.occupationTeacher,
                Occupation_Entrepreneur: input.occupationEntrepreneur,
                Occupation_Doctor: input.occupationDoctor,
                Occupation_Journalist: input.occupationJournalist,
                Occupation_Manager: input.occupationManager,
                Occupation_Musician: input.occupationMucisian,
                Occupation_Writer: input.occupationWriter
            )
            print("Prediction result: \(output.Credit_Score)")
            print("Class Probability: \(output.classProbability)")
            print("Feature Name: \(output.featureNames)")
            return output
        } catch {
            print("Error during prediction: \(error)")
            return nil
        }
    }
}

