//  TreasuresViewModel.swift
//  TreasureHunt
//
//  Created by Kristián Cupra on 27.01.2025.
//

import SwiftUI
import Charts

struct StatisticsView: View {
    @StateObject private var viewModel = StatisticsViewModel()
    @State private var selectedTimeFrame: TimeFrame = .daily
    @State private var selectedChart: ChartType = .steps

    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Picker("Time Frame", selection: $selectedTimeFrame) {
                    ForEach(TimeFrame.allCases, id: \.self) { timeFrame in
                        Text(timeFrame.rawValue.capitalized)
                            .tag(timeFrame)
                            .foregroundColor(.white)
                    }
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color(hex: "1DFAE2").opacity(0.2))
                        .padding(.horizontal, -10)
                )
                .tint(Color(hex: "1DFAE2"))

                Picker("Chart Type", selection: $selectedChart) {
                    Text("Steps").tag(ChartType.steps)
                        .foregroundColor(.white)
                    Text("Calories").tag(ChartType.calories)
                        .foregroundColor(.white)
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color(hex: "1DFAE2").opacity(0.2))
                        .padding(.horizontal, -10)
                )
                .tint(Color(hex: "1DFAE2"))

                if selectedChart == .steps {
                    if let stepsData = viewModel.getStepsData(for: selectedTimeFrame) {
                        VStack(alignment: .leading) {
                            Text("Steps")
                                .font(.headline)
                                .foregroundColor(.white)
                                .padding(.leading)

                            Chart(stepsData) {
                                BarMark(
                                    x: .value("Label", $0.label),
                                    y: .value("Steps", $0.value)
                                )
                                .foregroundStyle(Color(hex: "1DFAE2").opacity(0.8))
                            }
                            .chartXAxis {
                                AxisMarks(values: viewModel.getCustomXAxisLabels(for: selectedTimeFrame)) { value in
                                    AxisValueLabel()
                                        .foregroundStyle(Color(hex: "1DFAE2"))
                                }
                            }
                            .chartYAxis {
                                AxisMarks { value in
                                    AxisValueLabel()
                                        .foregroundStyle(Color(hex: "1DFAE2"))
                                    AxisTick()
                                        .foregroundStyle(Color(hex: "1DFAE2"))
                                    AxisGridLine()
                                        .foregroundStyle(Color.white.opacity(0.2))
                                }
                            }
                            .frame(height: 200)
                            .background(
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(Color.black.opacity(0.3))
                            )
                            .padding()
                        }
                    } else {
                        Text("No data available for steps")
                            .foregroundColor(.gray)
                    }
                } else if selectedChart == .calories {
                    if let caloriesData = viewModel.getCaloriesData(for: selectedTimeFrame) {
                        VStack(alignment: .leading) {
                            Text("Calories Burned")
                                .font(.headline)
                                .foregroundColor(.white)
                                .padding(.leading)

                            Chart(caloriesData) {
                                BarMark(
                                    x: .value("Label", $0.label),
                                    y: .value("Calories", $0.value)
                                )
                                .foregroundStyle(Color(hex: "1DFAE2").opacity(0.8))
                            }
                            .chartXAxis {
                                AxisMarks(values: viewModel.getCustomXAxisLabels(for: selectedTimeFrame)) { value in
                                    AxisValueLabel()
                                        .foregroundStyle(Color(hex: "1DFAE2"))
                                }
                            }
                            .chartYAxis {
                                AxisMarks { value in
                                    AxisValueLabel()
                                        .foregroundStyle(Color(hex: "1DFAE2"))
                                    AxisTick()
                                        .foregroundStyle(Color(hex: "1DFAE2"))
                                    AxisGridLine()
                                        .foregroundStyle(Color.white.opacity(0.2))
                                }
                            }
                            .frame(height: 200)
                            .background(
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(Color.black.opacity(0.3))
                            )
                            .padding()
                        }
                    } else {
                        Text("No data available for calories")
                            .foregroundColor(.gray)
                    }
                }

                Spacer()
            }
            .padding()
            .background(Color.background.ignoresSafeArea())
            .onAppear {
                viewModel.fetchHealthData()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color.background, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Statistics")
                    .font(.headline)
                    .foregroundColor(.white)
            }
        }
    }
}

// MARK: - Time Frame Enum
enum TimeFrame: String, CaseIterable {
    case daily, weakly, monthly, yearly
}

// MARK: - Chart Type Enum (Steps or Calories)
enum ChartType {
    case steps, calories
}

// MARK: - Data Model for Chart Entries
struct ChartDataEntry: Identifiable {
    let id = UUID()
    let label: String
    let value: Double
}
