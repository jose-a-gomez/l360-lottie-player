import SwiftUI

struct JSONViewerView: View {
    @EnvironmentObject var viewModel: LottieViewModel
    @State private var searchText = ""

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.rawJSON.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "curlybraces")
                            .font(.system(size: 48))
                            .foregroundColor(.secondary)
                        Text("No JSON data")
                            .foregroundColor(.secondary)
                        Text("Load an animation to view its JSON")
                            .font(.caption)
                            .foregroundColor(.tertiary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        Text(viewModel.rawJSON)
                            .font(.system(.caption, design: .monospaced))
                            .textSelection(.enabled)
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
            .navigationTitle("JSON")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        UIPasteboard.general.string = viewModel.rawJSON
                    } label: {
                        Image(systemName: "doc.on.doc")
                    }
                    .disabled(viewModel.rawJSON.isEmpty)
                }
            }
            .searchable(text: $searchText, prompt: "Search JSON")
        }
    }
}
