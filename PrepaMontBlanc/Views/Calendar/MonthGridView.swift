import SwiftUI

enum DayStatus: Equatable {
    case done, rest, missed, upcoming, none

    var color: Color {
        switch self {
        case .done: return .statusDone
        case .rest: return .stoneGray
        case .missed: return .statusMissed
        case .upcoming: return .glacierBlueLight
        case .none: return .clear
        }
    }
}

struct MonthGridView: View {
    let monthDate: Date
    let sessions: [WorkoutSession]
    let onSelectDay: (Date) -> Void

    private let calendar = Calendar.current
    private let columns = Array(repeating: GridItem(.flexible()), count: 7)

    private var weekdaySymbols: [String] {
        let symbols = calendar.veryShortStandaloneWeekdaySymbols
        // Recale sur Lundi -> Dimanche pour l'affichage francophone.
        return Array(symbols[1...]) + [symbols[0]]
    }

    private var daysInMonth: [Date?] {
        guard let monthInterval = calendar.dateInterval(of: .month, for: monthDate) else { return [] }
        let firstDay = monthInterval.start
        let weekday = calendar.component(.weekday, from: firstDay) // 1 = dimanche
        let leadingBlanks = (weekday + 5) % 7 // décale pour démarrer la semaine le lundi

        var days: [Date?] = Array(repeating: nil, count: leadingBlanks)
        var cursor = firstDay
        while cursor < monthInterval.end {
            days.append(cursor)
            guard let next = calendar.date(byAdding: .day, value: 1, to: cursor) else { break }
            cursor = next
        }
        return days
    }

    private func status(for date: Date) -> DayStatus {
        guard let session = WorkoutManager.session(on: date, in: sessions) else { return .none }
        if session.isRestDay { return .rest }
        if session.isCompleted { return .done }
        if calendar.startOfDay(for: date) < calendar.startOfDay(for: .now) { return .missed }
        return .upcoming
    }

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                ForEach(weekdaySymbols, id: \.self) { symbol in
                    Text(symbol.uppercased())
                        .font(.caption2.bold())
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                }
            }

            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(Array(daysInMonth.enumerated()), id: \.offset) { _, day in
                    if let day {
                        let dayStatus = status(for: day)
                        DayCell(day: day, status: dayStatus, isToday: calendar.isDateInToday(day))
                            .onTapGesture {
                                guard dayStatus != .none else { return }
                                onSelectDay(day)
                            }
                    } else {
                        Color.clear.frame(height: 40)
                    }
                }
            }
        }
    }
}

private struct DayCell: View {
    let day: Date
    let status: DayStatus
    let isToday: Bool

    var body: some View {
        VStack(spacing: 3) {
            Text("\(Calendar.current.component(.day, from: day))")
                .font(.footnote.weight(isToday ? .bold : .regular))
            Circle()
                .fill(status.color)
                .frame(width: 6, height: 6)
                .opacity(status == .none ? 0 : 1)
        }
        .frame(height: 40)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .stroke(isToday ? Color.glacierBlue : .clear, lineWidth: 1.5)
        )
    }
}
