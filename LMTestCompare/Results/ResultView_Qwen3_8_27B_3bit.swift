//
//  ResultView_Qwen3_8_27B_3bit.swift
//  LMTestCompare
//
//  Created by Casey Fleser on 12/30/26.
//

import SwiftUI

// MARK: - Unit Definition

extension ResultView_Qwen3_8_27B_3bit {
    enum LengthUnit: String, CaseIterable, Identifiable {
        case kilometers
        case miles
        case meters
        case feet

        var id: String { rawValue }

        var displayName: String {
            switch self {
            case .kilometers: return "Kilometers"
            case .miles:      return "Miles"
            case .meters:     return "Meters"
            case .feet:       return "Feet"
            }
        }

        var abbreviation: String {
            switch self {
            case .kilometers: return "km"
            case .miles:      return "mi"
            case .meters:     return "m"
            case .feet:       return "ft"
            }
        }

        /// Exact conversion factor from this unit to meters (the base unit).
        var conversionFactorToMeters: Double {
            switch self {
            case .kilometers: return 1000.0
            case .miles:      return 1609.344   // 5280 ft × 0.3048 m/ft
            case .meters:     return 1.0
            case .feet:       return 0.3048       // exact SI definition
            }
        }
    }
}

// MARK: - Content View

struct ResultView_Qwen3_8_27B_3bit: View {

    // State
    @State private var inputText: String = ""
    @State private var fromUnit: LengthUnit = .kilometers
    @State private var toUnit:   LengthUnit = .miles

    // Derived result (recomputed automatically when any @State changes)
    private var resultValue: Double? {
        guard let inputValue = Double(inputText), inputValue >= 0 else { return nil }
        let meters = inputValue * fromUnit.conversionFactorToMeters
        return meters / toUnit.conversionFactorToMeters
    }

    var body: some View {
        VStack(spacing: 20) {

            // Title
            Text("Length Converter")
                .font(.largeTitle)
                .fontWeight(.bold)

            // Input field + "From" picker
            VStack(spacing: 12) {
                TextField("Enter value", text: $inputText)
                    .keyboardType(.decimalPad)
                    .textFieldStyle(.roundedBorder)

                Picker("From", selection: $fromUnit) {
                    ForEach(LengthUnit.allCases) { unit in
                        Text(unit.displayName).tag(unit)
                    }
                }
                .pickerStyle(.segmented)
            }

            // Swap button
            Button {
                withAnimation(.spring(duration: 0.3)) {
                    let temp = fromUnit
                    fromUnit = toUnit
                    toUnit = temp
                }
            } label: {
                Image(systemName: "arrow.up.arrow.down")
                    .font(.title3)
                    .frame(height: 36)
            }
            .accessibilityLabel("Swap input and output units")

            // "To" picker
            Picker("To", selection: $toUnit) {
                ForEach(LengthUnit.allCases) { unit in
                    Text(unit.displayName).tag(unit)
                }
            }
            .pickerStyle(.segmented)

            // Result display
            Group {
                if let result = resultValue {
                    Text("Result: \(result, format: .number.precision(.fractionLength(2))) \(toUnit.abbreviation)")
                        .font(.title2)
                        .fontWeight(.semibold)
                } else {
                    Text("Enter a numeric value")
                        .font(.title2)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(minHeight: 30)

            // Full conversion table (shows input value in every unit)
            if let inputValue = Double(inputText), inputValue >= 0 {
                let meters = inputValue * fromUnit.conversionFactorToMeters

                VStack(alignment: .leading, spacing: 10) {
                    Text("All Conversions")
                        .font(.headline)

                    ForEach(LengthUnit.allCases) { unit in
                        HStack {
                            Text(unit.displayName)
                                .frame(width: 110, alignment: .leading)

                            Text(meters / unit.conversionFactorToMeters,
                                 format: .number.precision(.fractionLength(2)))
                            .frame(width: 120, alignment: .trailing)

                            Text(unit.abbreviation)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.gray.opacity(0.12))
                )
            }

            Spacer()
        }
        .padding(20)
    }
}

// MARK: - Preview

#Preview {
    ResultView_Qwen3_8_27B_3bit()
}
