//
//  ResultView_Qwen4_35B_A3B_oQ4e.swift
//  LMTestCompare
//
//  Created by Casey Fleser on 12/31/26.
//

import SwiftUI

// MARK: - Unit Model

/// Supported length units. Each unit knows how many meters one of it represents.

extension ResultView_Qwen4_35B_A3B_oQ4e {
    enum LengthUnit: String, CaseIterable, Identifiable {
        case kilometer = "Kilometers"
        case mile      = "Miles"
        case meter     = "Meters"
        case foot      = "Feet"

        var id: String { rawValue }

        /// Conversion factor: 1 of this unit = N meters.
        var metersPerUnit: Double {
            switch self {
            case .kilometer: return 1_000
            case .mile:      return 1_609.344
            case .meter:     return 1
            case .foot:      return 0.3048
            }
        }

        /// Short symbol shown next to values.
        var symbol: String {
            switch self {
            case .kilometer: return "km"
            case .mile:      return "mi"
            case .meter:     return "m"
            case .foot:      return "ft"
            }
        }
    }
}

// MARK: - ContentView

struct ResultView_Qwen4_35B_A3B_oQ4e: View {

    // Raw text input. Kept as String so partial entries like "3." or "" are valid.
    @State private var inputText: String = ""

    @State private var fromUnit: LengthUnit = .kilometer
    @State private var toUnit:   LengthUnit = .meter

    // MARK: Computed conversion

    /// Parsed numeric value of the input (0 if empty or invalid).
    private var inputValue: Double {
        Double(inputText.replacingOccurrences(of: ",", with: ".")) ?? 0
    }

    /// Converted value in the destination unit.
    private var convertedValue: Double {
        let meters = inputValue * fromUnit.metersPerUnit
        return meters / toUnit.metersPerUnit
    }

    /// Formatted output string.
    private var formattedResult: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 6
        formatter.minimumFractionDigits = 0
        formatter.usesGroupingSeparator = true
        let number = NSNumber(value: convertedValue)
        return formatter.string(from: number) ?? "—"
    }

    // MARK: Body

    var body: some View {
        NavigationStack {
            Form {
                Section("Value") {
                    TextField("Enter a number", text: $inputText)
                        .keyboardType(.decimalPad)
                        .autocorrectionDisabled()
                }

                Section("From") {
                    Picker("From", selection: $fromUnit) {
                        ForEach(LengthUnit.allCases) { unit in
                            Text("\(unit.rawValue) (\(unit.symbol))").tag(unit)
                        }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                }

                Section("To") {
                    Picker("To", selection: $toUnit) {
                        ForEach(LengthUnit.allCases) { unit in
                            Text("\(unit.rawValue) (\(unit.symbol))").tag(unit)
                        }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                }

                Section("Result") {
                    HStack {
                        Text(formattedResult)
                            .font(.title2.weight(.semibold))
                            .textSelection(.enabled)
                        Spacer()
                        Text(toUnit.symbol)
                            .foregroundStyle(.secondary)
                    }

                    Button {
                        swap(&fromUnit, &toUnit)
                    } label: {
                        Label("Swap units", systemImage: "arrow.up.arrow.down")
                    }
                    .disabled(fromUnit == toUnit)
                }
            }
            .navigationTitle("Length Converter")
        }
        .frame(height: 400) // Added manually to allow layout.
                            // Not the model's fault however since it wasn't told the view would sit inside another ScrollView
    }
}

// MARK: - Preview

#Preview {
    ResultView_Qwen4_35B_A3B_oQ4e()
}
