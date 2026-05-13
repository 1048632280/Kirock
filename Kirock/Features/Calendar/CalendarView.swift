import SwiftUI

struct CalendarView: View {
    @Environment(\.presentationMode) private var presentationMode
    @EnvironmentObject private var themeManager: ThemeManager
    @StateObject private var viewModel = CalendarViewModel()

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 7)

    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                monthHeader
                weekdayHeader

                LazyVGrid(columns: columns, spacing: 8) {
                    ForEach(viewModel.days) { day in
                        CalendarCell(
                            day: day,
                            accent: themeManager.accent,
                            isToday: day.date.map { Calendar.kirock.isDateInToday($0) } ?? false
                        ) {
                            if let date = day.date {
                                viewModel.select(date)
                            }
                        }
                    }
                }

                Spacer()
            }
            .padding(22)
            .background(AppColors.background.ignoresSafeArea())
            .navigationTitle(Text("calendar.title"))
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(trailing: Button("action.done") {
                presentationMode.wrappedValue.dismiss()
            })
        }
        .navigationViewStyle(.stack)
        .sheet(item: Binding(
            get: { viewModel.selectedDate.map { SelectedCalendarDate(date: $0) } },
            set: { item in viewModel.selectedDate = item?.date }
        )) { _ in
            DetailSheet(
                date: viewModel.selectedDate ?? Date(),
                records: viewModel.selectedRecords,
                accent: themeManager.accent,
                onDelete: viewModel.confirmDelete
            )
        }
        .alert(item: $viewModel.recordPendingDeletion) { _ in
            Alert(
                title: Text("delete.record.title"),
                message: Text("delete.record.message"),
                primaryButton: .destructive(Text("action.delete")) {
                    viewModel.deletePendingRecord()
                },
                secondaryButton: .cancel()
            )
        }
        .onAppear(perform: viewModel.refresh)
        .gesture(
            DragGesture(minimumDistance: 36)
                .onEnded { value in
                    if value.translation.width < -36 {
                        viewModel.moveMonth(by: 1)
                    } else if value.translation.width > 36 {
                        viewModel.moveMonth(by: -1)
                    }
                }
        )
    }

    private var monthHeader: some View {
        HStack(spacing: 12) {
            Button {
                viewModel.moveMonth(by: -1)
            } label: {
                Image(systemName: "chevron.left")
                    .frame(width: 40, height: 40)
            }
            .buttonStyle(.plain)

            Spacer()

            Text(viewModel.monthTitle)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundColor(AppColors.primaryText)

            Spacer()

            Button {
                viewModel.moveMonth(by: 1)
            } label: {
                Image(systemName: "chevron.right")
                    .frame(width: 40, height: 40)
            }
            .buttonStyle(.plain)
        }
        .foregroundColor(themeManager.accent.color)
    }

    private var weekdayHeader: some View {
        HStack {
            ForEach(viewModel.weekdaySymbols, id: \.self) { symbol in
                Text(symbol)
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundColor(AppColors.secondaryText)
                    .frame(maxWidth: .infinity)
            }
        }
    }
}

private struct SelectedCalendarDate: Identifiable {
    let date: Date
    var id: Date { date }
}
