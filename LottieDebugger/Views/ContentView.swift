import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @EnvironmentObject var viewModel: LottieViewModel
    @State private var showingFileImporter = false
    @State private var showingURLInput = false
    @State private var urlString = ""

    var body: some View {
        TabView {
            AnimationPlayerView()
                .tabItem {
                    Label("Player", systemImage: "play.circle")
                }

            FrameInspectorView()
                .tabItem {
                    Label("Inspector", systemImage: "info.circle")
                }

            LayerTreeView()
                .tabItem {
                    Label("Layers", systemImage: "square.3.layers.3d")
                }

            JSONViewerView()
                .tabItem {
                    Label("JSON", systemImage: "curlybraces")
                }

            ErrorConsoleView()
                .tabItem {
                    Label("Console", systemImage: "exclamationmark.triangle")
                }
        }
        .toolbar {
            ToolbarItemGroup(placement: .navigationBarTrailing) {
                Menu {
                    Button {
                        showingFileImporter = true
                    } label: {
                        Label("Import from File", systemImage: "doc")
                    }

                    Button {
                        showingURLInput = true
                    } label: {
                        Label("Load from URL", systemImage: "link")
                    }

                    Button {
                        viewModel.loadBundledSample()
                    } label: {
                        Label("Load Sample", systemImage: "star")
                    }
                } label: {
                    Image(systemName: "plus.circle")
                }
            }
        }
        .fileImporter(
            isPresented: $showingFileImporter,
            allowedContentTypes: [UTType.json],
            allowsMultipleSelection: false
        ) { result in
            switch result {
            case .success(let urls):
                if let url = urls.first {
                    viewModel.loadFromFile(url: url)
                }
            case .failure(let error):
                viewModel.addError("File import failed: \(error.localizedDescription)")
            }
        }
        .alert("Load from URL", isPresented: $showingURLInput) {
            TextField("https://...", text: $urlString)
            Button("Load") {
                viewModel.loadFromURL(urlString)
                urlString = ""
            }
            Button("Cancel", role: .cancel) {
                urlString = ""
            }
        } message: {
            Text("Enter the URL of a Lottie JSON file")
        }
        .onAppear {
            if viewModel.animationData == nil {
                viewModel.loadBundledSample()
            }
        }
    }
}
