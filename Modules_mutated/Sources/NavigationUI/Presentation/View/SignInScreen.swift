import DesignSystem
import EMCore
import SessionComponent
import SwiftUI

/// Lists the test accounts and signs in as the one that is chosen. This stands
/// in for signing in through the company's identity provider.
struct SignInScreen<ViewModel: SignInViewModel>: View {
    let viewModel: ViewModel

    var body: some View {
        DSScreen { content }
            .navigationTitle(Text(NavigationStrings.signInTitle))
            .dsAnnouncing(viewModel.state.announcement.map {
                DSAnnouncement(id: $0.id, text: String(localized: NavigationStrings.signInAnnouncement($0.name)))
            })
            .task { await viewModel.load() }
    }

    @ViewBuilder
    private var content: some View {
        Text(NavigationStrings.signInIntro).dsTextStyle(.body, .secondary)
        switch viewModel.state.accounts {
        case .loading:
            DSLoadingBlock(NavigationStrings.signInLoading)
        case .failed:
            DSMessage(NavigationStrings.signInFailed) {
                DSButton(NavigationStrings.signInTryAgain, kind: .secondary) { Task { await viewModel.load() } }
            }
        case .loaded(let accounts):
            group(NavigationStrings.signInManagers, accounts.filter { !$0.isHead })
            group(NavigationStrings.signInHead, accounts.filter(\.isHead))
            if viewModel.state.signInFailed {
                DSStatusText(String(localized: NavigationStrings.signInError), tone: .bad)
            }
        }
    }

    @ViewBuilder
    private func group(_ title: LocalizedStringResource, _ accounts: [Viewer]) -> some View {
        if !accounts.isEmpty {
            DSSectionHeader(title)
            DSRowList {
                ForEach(accounts) { account in
                    DSRowButton { Task { await viewModel.signIn(accountID: account.id) } } content: {
                        DSAccountRow(
                            name: account.name, detail: account.summary,
                            isLoading: viewModel.state.signingInID == account.id
                        )
                    }
                    .disabled(viewModel.state.signingInID != nil)
                }
            }
        }
    }
}

extension Viewer {
    var isHead: Bool {
        if case .headOfEngineering = role { true } else { false }
    }
}
