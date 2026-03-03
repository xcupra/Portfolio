import Foundation
import HealthKit
 
class StatisticsViewModel: ObservableObject {
    @Published private var stepsData: [TimeFrame: [ChartDataEntry]] = [:]
    @Published private var caloriesData: [TimeFrame: [ChartDataEntry]] = [:]
    
    private let healthStore = HKHealthStore()
    
    func fetchHealthData() {
        let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount)!
        let calorieType = HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned)!
        
        healthStore.requestAuthorization(toShare: nil, read: [stepType, calorieType]) { success, error in
            if success {
                self.fetchStepsAndCalories(for: [.daily, .weakly, .monthly, .yearly])
            } else if let error = error {
            }
        }
    }
    
    private func fetchStepsAndCalories(for timeFrames: [TimeFrame]) {
        let calendar = Calendar.current
        let now = Date()
        
        for timeFrame in timeFrames {
            var intervalComponents = DateComponents()
            var startDate: Date?
            
            switch timeFrame {
            case .daily:
                intervalComponents.hour = 1
                startDate = calendar.startOfDay(for: now)
            case .weakly:
                intervalComponents.day = 1
                startDate = calendar.date(byAdding: .day, value: -6, to: calendar.startOfDay(for: now))
            case .monthly:
                intervalComponents.day = 1
                startDate = calendar.date(byAdding: .day, value: -30, to: now)
            case .yearly:
                intervalComponents.month = 1
                startDate = calendar.date(from: DateComponents(year: calendar.component(.year, from: now), month: 1, day: 1))
            }
            
            guard let startDate else { continue }
            
            let predicate = HKQuery.predicateForSamples(withStart: startDate, end: now, options: [])
            
            let stepQuery = HKStatisticsCollectionQuery(
                quantityType: HKQuantityType.quantityType(forIdentifier: .stepCount)!,
                quantitySamplePredicate: predicate,
                options: [.cumulativeSum],
                anchorDate: startDate,
                intervalComponents: intervalComponents
            )
            
            stepQuery.initialResultsHandler = { _, results, error in
                guard let results else { return }
                
                var stepsEntries: [ChartDataEntry] = self.generatePlaceholders(forTimeFrame: timeFrame)
                
                results.enumerateStatistics(from: startDate, to: now) { statistics, _ in
                    if let sumQuantity = statistics.sumQuantity() {
                        let steps = sumQuantity.doubleValue(for: HKUnit.count())
                        let label = self.formatLabel(forTimeFrame: timeFrame, date: statistics.startDate)
                        
                        if let index = stepsEntries.firstIndex(where: { $0.label == label }) {
                            stepsEntries[index] = ChartDataEntry(label: label, value: steps)
                        }
                    }
                }
                
                DispatchQueue.main.async {
                    self.stepsData[timeFrame] = stepsEntries
                    self.caloriesData[timeFrame] = self.stepsToCalories(stepsEntries)
                }
            }
            
            healthStore.execute(stepQuery)
        }
    }

    private func generatePlaceholders(forTimeFrame timeFrame: TimeFrame) -> [ChartDataEntry] {
        var placeholders: [ChartDataEntry] = []
        let formatter = DateFormatter()
        let calendar = Calendar.current

        switch timeFrame {
        case .daily:
            for hour in 0..<24 {
                placeholders.append(ChartDataEntry(label: String(format: "%02d", hour), value: 0))
            }
        case .weakly:
            formatter.dateFormat = "E"
            // Generovanie posledných 7 dní (vrátane dneška)
            for i in (0...6).reversed() {
                if let date = calendar.date(byAdding: .day, value: -i, to: Date()) {
                    placeholders.append(ChartDataEntry(label: formatter.string(from: date), value: 0))
                }
            }
        case .monthly:
            for day in 1...30 {
                placeholders.append(ChartDataEntry(label: "\(day)", value: 0))
            }
        case .yearly:
            formatter.dateFormat = "MMM"
            
            // Generovanie všetkých mesiacov od januára do decembra
            for month in Calendar.current.shortMonthSymbols {
                placeholders.append(ChartDataEntry(label: month, value: 0))
            }
        }

        return placeholders
    }
    
    private func formatLabel(forTimeFrame timeFrame: TimeFrame, date: Date) -> String {
        let formatter = DateFormatter()
        
        switch timeFrame {
        case .daily:
            formatter.dateFormat = "HH"
        case .weakly:
            formatter.dateFormat = "E"
        case .monthly:
            formatter.dateFormat = "d"
        case .yearly:
            formatter.dateFormat = "MMM"
        }
        
        return formatter.string(from: date)
    }
    
    private func stepsToCalories(_ stepsEntries: [ChartDataEntry]) -> [ChartDataEntry] {
        return stepsEntries.map { entry in
            let caloriesBurned = entry.value * 0.04
            return ChartDataEntry(label: entry.label, value: caloriesBurned)
        }
    }
    
    func getStepsData(for timeFrame: TimeFrame) -> [ChartDataEntry]? {
        return stepsData[timeFrame]
    }
 
    func getCaloriesData(for timeFrame: TimeFrame) -> [ChartDataEntry]? {
        return caloriesData[timeFrame]
    }
 
    func getCustomXAxisLabels(for timeFrame: TimeFrame) -> [String] {
        switch timeFrame {
        case .daily:
            return stride(from: 1, through: 24, by: 3).map { String(format: "%02d", $0) }
        case .weakly:
            return Calendar.current.shortWeekdaySymbols
        case .monthly:
            return stride(from: 1, through: 31, by: 3).map { "\($0)" }
        case .yearly:
            return Calendar.current.shortMonthSymbols
        }
    }
}
