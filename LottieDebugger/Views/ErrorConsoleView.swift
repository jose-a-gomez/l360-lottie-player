import SwiftUI

struct ErrorConsoleView: View {
    @EnvironmentObject var viewModel: LottieViewModel

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.errors.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "checkmark.circle")
                            .font(.system(size: 48))
                            .foregroundColor(.green)
                        Text("No messages")
                            .foregroundColor(.secondary)
                        Text("Errors and warnings will appear here")
                            .font(.caption)
                            .foregroundColor(.tertiary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        ForEach(viewModel.errors) { entry in
                            HStack(alignment: .top, spacing: 8) {
                                Image(systemName: iconForLevel(entry.level))
                                    .foregroundColor(colorForLevel(entry.level))
                                    .font(.caption)
                                    .frame(width: 16, alignment: .center)
                                    .padding(.top, 2)

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(entry.message)
                                        .font(.callout)

                                    Text(entry.timestamp, style: .time)
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Console (\(viewModel.errors.count))")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Clear") {
                        viewModel.clearErrors()
                    }
                    .disabled(viewModel.errors.isEmpty)
                }
            }
        }
    }

    private func iconForLevel(_ level: ErrorEntry.ErrorLevel) -> String {
        switch level {
        case .error: return "xmark.circle.fill"
        case .warning: return "exclamationmark.triangle.fill"
        case .info: return "info.circle.fill"
        }
    }

    private func colorForLevel(_ level: ErrorEntry.ErrorLevel) -> Color {
        switch level {
        case .error: return .red
        case .warning: return .orange
        case .info: return .blue
        }
    }
}
