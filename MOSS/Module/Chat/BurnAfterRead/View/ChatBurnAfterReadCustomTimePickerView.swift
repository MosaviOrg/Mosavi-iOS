//
//  ChatBurnAfterReadCustomTimePickerView.swift
//  MOSS
//

import SnapKit
import UIKit

extension TimeUnitLocalized {
    fileprivate var range: ClosedRange<Int> {
        switch self {
        case .second: return 5...59 // only for test
        case .minute: return 5...59
        case .hour: return 1...23
        case .day: return 1...6
        case .week: return 1...4
        }
    }
}

class ChatBurnAfterReadCustomTimePickerView: UIView {
    typealias TimeUnit = TimeUnitLocalized

    // MARK: - Properties
    private let pickerView = UIPickerView()
    private var timeUnits: [TimeUnit] = []
    private var currentUnitIndex = 0  // tracks the currently selected unit index

    var selectedValue: Int {
        // Safety check: ensure the pickerView has two components and is loaded correctly
        guard pickerView.numberOfComponents > 1 else {
            return timeUnits[0].range.lowerBound
        }
        let selectedUnit = timeUnits[pickerView.selectedRow(inComponent: 1)]
        return selectedUnit.range.lowerBound + pickerView.selectedRow(inComponent: 0)
    }

    var selectedUnit: TimeUnit {
        // Safety check: ensure the pickerView has two components and is loaded correctly
        guard pickerView.numberOfComponents > 1 else {
            return timeUnits[0]
        }
        return timeUnits[pickerView.selectedRow(inComponent: 1)]
    }

    /// Returns the currently selected time value converted to seconds
    var selectedTimeInSeconds: Int {
        let value = selectedValue
        let unit = selectedUnit

        return value * unit.inSeconds
    }

    // MARK: - Initialization
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupPickerView()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupPickerView()
    }

    // MARK: - Setup
    private func setupPickerView() {
        timeUnits = [.minute, .hour, .day, .week]
        currentUnitIndex = 0  // Initialize the current unit index

        pickerView.dataSource = self
        pickerView.delegate = self

        addSubview(pickerView)
        pickerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        // Default selection
        pickerView.selectRow(0, inComponent: 0, animated: false)
        pickerView.selectRow(0, inComponent: 1, animated: false)
    }

    // MARK: - Public Methods
    func selectValue(_ value: Int, unit: TimeUnit) {
        // Select the unit first
        if let unitIndex = timeUnits.firstIndex(of: unit) {
            pickerView.selectRow(unitIndex, inComponent: 1, animated: true)
        }

        // Then select the value
        let valueToSelect = min(max(value, unit.range.lowerBound), unit.range.upperBound)
        let rowIndex = valueToSelect - unit.range.lowerBound
        pickerView.selectRow(rowIndex, inComponent: 0, animated: true)
    }

    /// Sets the picker value from the given number of seconds
    func setTimeInSeconds(_ seconds: Int) {
        let (value, unit) = TimeUnit.convertToTimeUnit(seconds, precision: 0)
        let intValue = (value as NSDecimalNumber).intValue
        selectValue(intValue, unit: unit)
    }
}

// MARK: - UIPickerViewDataSource
extension ChatBurnAfterReadCustomTimePickerView: UIPickerViewDataSource {
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 2  // Left: values, Right: units
    }

    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        if component == 0 {
            // Values component
            // Safety check: ensure the pickerView has two components
            guard pickerView.numberOfComponents > 1 else {
                return timeUnits[0].range.count
            }
            let selectedUnit = timeUnits[pickerView.selectedRow(inComponent: 1)]
            return selectedUnit.range.count
        } else {
            // Units component
            return timeUnits.count
        }
    }
}

// MARK: - UIPickerViewDelegate
extension ChatBurnAfterReadCustomTimePickerView: UIPickerViewDelegate {
    func pickerView(_ pickerView: UIPickerView, rowHeightForComponent component: Int) -> CGFloat {
        return 48.0
    }

    func pickerView(_ pickerView: UIPickerView, widthForComponent component: Int) -> CGFloat {
        return 80.0
    }

    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        if component == 0 {
            // Values component
            // Safety check: ensure the pickerView has two components
            guard pickerView.numberOfComponents > 1 else {
                return String(timeUnits[0].range.lowerBound + row)
            }
            let selectedUnit = timeUnits[pickerView.selectedRow(inComponent: 1)]
            return String(selectedUnit.range.lowerBound + row)
        } else {
            // Units component
            return timeUnits[row].localized
        }
    }

    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        if component == 1 {
            // When the right-hand time unit changes, adjust the left-hand value
            // Get the previously selected actual value
            let previouslySelectedValueRow = pickerView.selectedRow(inComponent: 0)
            let previousUnit = timeUnits[currentUnitIndex]  // use the saved current unit index
            let previousActualValue = previousUnit.range.lowerBound + previouslySelectedValueRow

            // Update the current unit index to the newly selected index
            currentUnitIndex = row

            // Reload the left list
            pickerView.reloadComponent(0)

            // Get the new time unit and its range
            let newUnit = timeUnits[row]
            let newMaxValue = newUnit.range.upperBound
            let newMinValue = newUnit.range.lowerBound

            // Adjust the value based on the actual value:
            // 1. If the original value is within the new unit's range, keep it
            // 2. If the original value exceeds the new unit's upper limit, set it to the limit
            // 3. If the original value is below the new unit's lower limit, set it to the limit
            var newValue = previousActualValue
            if newValue > newMaxValue {
                newValue = newMaxValue
            } else if newValue < newMinValue {
                newValue = newMinValue
            }

            // Compute the new row index and select it
            let newRow = newValue - newUnit.range.lowerBound
            pickerView.selectRow(newRow, inComponent: 0, animated: false)
        }
    }
}
