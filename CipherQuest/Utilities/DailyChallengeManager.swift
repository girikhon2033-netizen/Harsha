
import Foundation

class DailyChallengeManager {
    static let shared = DailyChallengeManager()
    
    private let definitionsKey = "CompletedDailyChallenges"
    private let lastPlayedKey = "LastPlayedDailyChallengeDate"
    private let dailyStreakKey = "DailyChallengeStreak"
    
    // Returns a set of all completed date seeds
    var completedDates: Set<Int> {
        let array = UserDefaults.standard.array(forKey: definitionsKey) as? [Int] ?? []
        return Set(array)
    }
    
    private init() {}
    
    // Returns a unique seed for the day (YYYYMMDD)
    var todaySeed: Int {
        return seed(for: Date())
    }
    
    func seed(for date: Date) -> Int {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd"
        let dateString = formatter.string(from: date)
        return Int(dateString) ?? 0
    }
    
    // Returns the date string for display (e.g., "Oct 24")
    var todayDateString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return formatter.string(from: Date())
    }
    
    var isChallengeCompletedToday: Bool {
        return completedDates.contains(todaySeed)
    }
    
    // Dynamic streak calculation based on history
    var currentStreak: Int {
        var streak = 0
        let calendar = Calendar.current
        var checkDate = Date()
        
        // If today is NOT completed, check if yesterday was completed to maintain streak
        if !isChallengeCompletedToday {
            checkDate = calendar.date(byAdding: .day, value: -1, to: Date())!
            if !completedDates.contains(seed(for: checkDate)) {
                return 0
            }
        }
        
        // Count consecutive days backwards
        while completedDates.contains(seed(for: checkDate)) {
            streak += 1
            checkDate = calendar.date(byAdding: .day, value: -1, to: checkDate)!
        }
        
        return streak
    }
    
    func markChallengeCompleted(for date: Date = Date()) {
        let seed = self.seed(for: date)
        if !completedDates.contains(seed) {
            // Update history
            var currentHistory = completedDates
            currentHistory.insert(seed)
            UserDefaults.standard.set(Array(currentHistory), forKey: definitionsKey)
            
            if Calendar.current.isDateInToday(date) {
                UserDefaults.standard.set(seed, forKey: lastPlayedKey)
            }
        }
    }
}
