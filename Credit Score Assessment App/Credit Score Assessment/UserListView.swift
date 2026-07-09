//
//  UserListView.swift
//  Credit Score Assessment
//
//  Created by Regina Celine Adiwinata on 24/04/26.
//

import SwiftUI
import UniformTypeIdentifiers

struct UserListView: View {
    @StateObject private var viewModel = InputViewModel()
    @StateObject private var store = AnalysisStore()
    @State private var selectedUserID: CreditData.ID?
    @State private var isImporting = false
    @State private var errorMessage: String?
    @State private var searchText = ""
    @State private var selectedMonth: String = "All"

    var availableMonths: [String] {
        let months = viewModel.users.map { $0.month }
        let unique = Array(Set(months)).sorted()
        return ["All"] + unique
    }

    var filteredUsers: [CreditData] {
        viewModel.users.filter { user in
            let matchMonth = selectedMonth == "All" || user.month == selectedMonth
            let matchSearch = searchText.isEmpty ||
                user.name.localizedCaseInsensitiveContains(searchText) ||
                user.SSN.localizedCaseInsensitiveContains(searchText)
            return matchMonth && matchSearch
        }
    }

    var body: some View {
        NavigationSplitView {
            VStack(spacing: 0) {
                // Search
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.secondary)
                    TextField("Search name or SSN...", text: $searchText)
                        .textFieldStyle(.plain)
                }
                .padding(8)
                .background(Color(NSColor.controlBackgroundColor))
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .padding(.horizontal, 12)
                .padding(.top, 8)

                // Month filter
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(availableMonths, id: \.self) { month in
                            Button {
                                selectedMonth = month
                            } label: {
                                Text(month)
                                    .font(.caption.weight(.medium))
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 5)
                                    .background(selectedMonth == month ? Color.accentColor : Color(NSColor.controlBackgroundColor))
                                    .foregroundStyle(selectedMonth == month ? .white : .primary)
                                    .clipShape(Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                }

                Divider()

                List(filteredUsers, selection: $selectedUserID) { user in
                    UserRowView(
                        user: user,
                        result: store.result(for: user.SSN, month: user.month)
                    )
                    .tag(user.id)
                }
                .overlay {
                    if viewModel.users.isEmpty {
                        ContentUnavailableView(
                            "No Data",
                            systemImage: "doc.text.below.ecg",
                            description: Text("Upload a CSV file to get started")
                        )
                    } else if filteredUsers.isEmpty {
                        ContentUnavailableView.search
                    }
                }
            }
            .navigationTitle("Credit Users")
            .navigationSubtitle("\(filteredUsers.count) users")
            .toolbar {
                ToolbarItem {
                    Button {
                        isImporting = true
                    } label: {
                        Label("Upload CSV", systemImage: "square.and.arrow.up")
                    }
                }
            }
        } detail: {
            if let id = selectedUserID,
               let user = viewModel.users.first(where: { $0.id == id }) {
                UserDetailView(detail: user, store: store)
            } else {
                ContentUnavailableView(
                    "Select a User",
                    systemImage: "person.crop.circle",
                    description: Text("Choose a user from the list")
                )
            }
        }
        .fileImporter(
            isPresented: $isImporting,
            allowedContentTypes: [.commaSeparatedText, .plainText],
            allowsMultipleSelection: false
        ) { result in
            switch result {
            case .success(let urls):
                guard let fileURL = urls.first else { return }
                guard fileURL.startAccessingSecurityScopedResource() else { return }
                defer { fileURL.stopAccessingSecurityScopedResource() }
                do {
                    let content = try String(contentsOf: fileURL, encoding: .utf8)
                    viewModel.loadCSV(content, fileName: fileURL.lastPathComponent)
                    store.clearAll() // hapus semua save saat CSV baru diupload
                    selectedMonth = "All"
                    selectedUserID = nil
                } catch {
                    errorMessage = error.localizedDescription
                }
            case .failure(let error):
                errorMessage = error.localizedDescription
            }
        }
    }
}

struct UserRowView: View {
    let user: CreditData
    let result: AnalysisResult?

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text("\(user.name) - \(Int(user.age))")
                    .font(.headline)
                Spacer()
                Text(user.occupation)
                    .font(.caption)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color.accentColor.opacity(0.8))
                    .clipShape(Capsule())
            }
            Text("SSN: \(user.SSN)")
                .font(.caption)
                .foregroundStyle(.secondary)
            HStack {
                Text("Annual Income:")
                Text(user.annualIncome, format: .currency(code: "USD"))
            }
            .font(.caption)
            .foregroundStyle(.secondary)

            // Status badges
            if let result = result {
                HStack(spacing: 6) {
                    ScoreBadge(score: result.creditScore)
                    ApprovalBadge(status: result.approvalStatus)
                }
                .padding(.top, 2)
            }
        }
        .padding(.vertical, 4)
    }
}

struct ApprovalBadge: View {
    let status: ApprovalStatus
    var color: Color {
        switch status {
        case .approved: return .green
        case .rejected: return .red
        case .pending: return .gray
        }
    }
    var body: some View {
        Text(status.rawValue)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(color.opacity(0.15))
            .foregroundStyle(color)
            .clipShape(Capsule())
    }
}
