import SwiftUI

struct LinkSheetContext: Identifiable {
    let id = UUID()
    let groupID: UUID
    let itemID: UUID?          // nil = add, non-nil = edit
    var name: String
    var urlString: String
}

struct LinkItemSheet: View {
    @ObservedObject private var loc = Localizer.shared
    @State var context: LinkSheetContext
    let onSave: (LinkSheetContext, URL) -> Void
    let onCancel: () -> Void
    @State private var showError = false

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(context.itemID == nil ? L(.linkSheetAddTitle) : L(.linkSheetEditTitle))
                .font(.headline)

            HStack(spacing: 12) {
                Text(L(.linkNameLabel))
                    .frame(width: 60, alignment: .trailing)
                TextField(L(.linkNamePlaceholder), text: $context.name)
                    .textFieldStyle(.roundedBorder)
            }

            HStack(spacing: 12) {
                Text(L(.linkURLLabel))
                    .frame(width: 60, alignment: .trailing)
                TextField(L(.linkURLPlaceholder), text: $context.urlString)
                    .textFieldStyle(.roundedBorder)
            }

            Text(L(.linkNameHint))
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.leading, 72)

            if showError {
                Text(L(.linkInvalidURL))
                    .font(.caption)
                    .foregroundColor(.red)
                    .padding(.leading, 72)
            }

            HStack {
                Spacer()
                Button(L(.commonCancel), action: onCancel)
                    .keyboardShortcut(.cancelAction)

                Button(context.itemID == nil ? L(.commonAdd) : L(.commonSave)) {
                    if let url = LinkValidator.normalize(context.urlString) {
                        onSave(context, url)
                    } else {
                        showError = true
                    }
                }
                .keyboardShortcut(.defaultAction)
                .buttonStyle(.borderedProminent)
            }
            .padding(.top, 4)
        }
        .padding(20)
        .frame(width: 420)
    }
}
