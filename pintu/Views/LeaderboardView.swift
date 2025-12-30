import SwiftUI
import SwiftData

/// Leaderboard view showing best times
struct LeaderboardView: View {
    @Query(sort: \GameRecord.completionTime, order: .forward) private var allRecords: [GameRecord]
    @State private var selectedDifficulty: Difficulty? = nil

    private var filteredRecords: [GameRecord] {
        if let difficulty = selectedDifficulty {
            return allRecords.filter { $0.difficulty == difficulty.rawValue }
        }
        return allRecords
    }

    var body: some View {
        ZStack {
            Color(hex: "1a1a2e")
                .ignoresSafeArea()

            VStack(spacing: 20) {
                // Filter buttons
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        FilterChip(title: "全部", isSelected: selectedDifficulty == nil) {
                            selectedDifficulty = nil
                        }

                        ForEach(Difficulty.allCases, id: \.self) { difficulty in
                            FilterChip(
                                title: difficulty.displayName,
                                isSelected: selectedDifficulty == difficulty
                            ) {
                                selectedDifficulty = difficulty
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                }

                // Records list
                if filteredRecords.isEmpty {
                    Spacer()
                    VStack(spacing: 16) {
                        Image(systemName: "trophy")
                            .font(.system(size: 60))
                            .foregroundColor(.white.opacity(0.3))
                        Text("暂无记录")
                            .font(.title2)
                            .foregroundColor(.white.opacity(0.5))
                        Text("完成拼图后记录将显示在这里")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.3))
                    }
                    Spacer()
                } else {
                    List {
                        ForEach(Array(filteredRecords.enumerated()), id: \.element.id) { index, record in
                            LeaderboardRow(rank: index + 1, record: record)
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .padding(.top, 20)
        }
        .navigationTitle("排行榜")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color(hex: "16213e"), for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }
}

/// Filter chip button
struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.medium))
                .foregroundColor(isSelected ? .white : .white.opacity(0.7))
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(isSelected ? Color(hex: "e94560") : Color(hex: "0f3460"))
                )
        }
    }
}

/// Single leaderboard row
struct LeaderboardRow: View {
    let rank: Int
    let record: GameRecord

    var body: some View {
        HStack(spacing: 16) {
            // Rank
            ZStack {
                Circle()
                    .fill(rankColor)
                    .frame(width: 40, height: 40)

                if rank <= 3 {
                    Image(systemName: "trophy.fill")
                        .foregroundColor(.white)
                } else {
                    Text("\(rank)")
                        .font(.headline)
                        .foregroundColor(.white)
                }
            }

            // Image name and difficulty
            VStack(alignment: .leading, spacing: 4) {
                Text(record.imageIdentifier)
                    .font(.headline)
                    .foregroundColor(.white)

                HStack(spacing: 8) {
                    Text(record.difficultyLevel.displayName)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color(hex: "533483"))
                        .cornerRadius(4)

                    Text(formatDate(record.completedAt))
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.5))
                }
            }

            Spacer()

            // Time
            Text(record.formattedTime)
                .font(.title2.weight(.bold).monospacedDigit())
                .foregroundColor(Color(hex: "e94560"))
        }
        .padding()
        .background(Color(hex: "16213e"))
        .cornerRadius(12)
    }

    private var rankColor: Color {
        switch rank {
        case 1: return .yellow
        case 2: return Color(hex: "c0c0c0") // Silver
        case 3: return Color(hex: "cd7f32") // Bronze
        default: return Color(hex: "0f3460")
        }
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM/dd"
        return formatter.string(from: date)
    }
}

#Preview {
    NavigationStack {
        LeaderboardView()
    }
}
