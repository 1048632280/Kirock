import SwiftUI

struct DetailSheet: View {
    let date: Date
    let records: [TapRecordItem]
    let accent: AppAccent
    let onDelete: (TapRecordItem) -> Void

    @State private var pendingDeletion: TapRecordItem?

    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.calendar = .kirock
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter
    }()

    private let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.calendar = .kirock
        formatter.dateStyle = .none
        formatter.timeStyle = .medium
        return formatter
    }()

    var body: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(dateFormatter.string(from: date))
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(AppColors.primaryText)

                    Text(String(format: NSLocalizedString("calendar.day.count", comment: ""), records.count))
                        .font(.system(size: 15, weight: .medium, design: .rounded))
                        .foregroundColor(AppColors.secondaryText)
                }

                if records.isEmpty {
                    Spacer()
                    Text("calendar.empty")
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundColor(AppColors.secondaryText)
                        .frame(maxWidth: .infinity)
                    Spacer()
                } else {
                    List {
                        ForEach(Array(records.enumerated()), id: \.element.id) { index, record in
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(timeFormatter.string(from: record.timestamp))
                                        .font(.system(size: 17, weight: .semibold, design: .rounded))

                                    Text(String(format: NSLocalizedString("calendar.record.index", comment: ""), index + 1))
                                        .font(.system(size: 13, weight: .medium, design: .rounded))
                                        .foregroundColor(AppColors.secondaryText)
                                }

                                Spacer()

                                Button {
                                    pendingDeletion = record
                                } label: {
                                    Image(systemName: "trash")
                                        .foregroundColor(.red)
                                        .frame(width: 40, height: 40)
                                }
                                .buttonStyle(.plain)
                            }
                            .listRowBackground(AppColors.background)
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .padding(22)
            .background(AppColors.background.ignoresSafeArea())
            .navigationBarHidden(true)
        }
        .navigationViewStyle(.stack)
        .alert(item: $pendingDeletion) { record in
            Alert(
                title: Text("delete.record.title"),
                message: Text("delete.record.message"),
                primaryButton: .destructive(Text("action.delete")) {
                    pendingDeletion = nil
                    onDelete(record)
                },
                secondaryButton: .cancel()
            )
        }
    }
}
