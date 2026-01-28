//
//  main.swift
//  Store
//
//  Created by Ted Neward on 2/29/24.
//

import Foundation

protocol SKU {
    var name : String { get }
    func price() -> Int
    
}

class Item: SKU {
    let name: String
    let priceEach: Int
    
    init(name: String, priceEach: Int) {
        self.name = name
        self.priceEach = priceEach
    }
    
    func price() -> Int {
        return priceEach
    }
}

class Receipt {
    private var scannedItems: [SKU] = []
    var pricingSchemes: [PricingScheme] = []
    
    func add(_ sku: SKU) {
        scannedItems.append(sku)
    }
    
    func total() -> Int {
        if pricingSchemes.isEmpty {
            // Default: sum all items
            return scannedItems.reduce(0) { $0 + $1.price() }
        } else {
            // Apply schemes
            var remainingItems = scannedItems
            var totalPrice = 0

            for scheme in pricingSchemes {
                totalPrice += scheme.apply(to: remainingItems)
                // Remove items covered by the scheme so they don't double-count
                // We'll assume schemes only apply to the matching items
                if let twoForOne = scheme as? TwoForOnePricing {
                    remainingItems.removeAll { $0.name == twoForOne.itemName }
                }
            }

            // Add any items not covered by any scheme
            totalPrice += remainingItems.reduce(0) { $0 + $1.price() }
            return totalPrice
        }
    }
    
    func items() -> [SKU] {
        return scannedItems
    }
    
    func output() -> String {
        var result = "Receipt:\n"

        for item in scannedItems {
            let dollars = Double(item.price()) / 100.0
            result += "\(item.name): $\(String(format: "%.2f", dollars))\n"
        }

        result += "------------------\n"
        let totalDollars = Double(total()) / 100.0
        result += "TOTAL: $\(String(format: "%.2f", totalDollars))"

        return result
    }
}


class Register {
    private var receipt = Receipt()
    
    func scan(_ sku: SKU) {
        receipt.add(sku)
    }
    
    func subtotal() -> Int {
        receipt.total()
    }
    
    func total() -> Receipt {
        let completedReceipt = receipt
        receipt = Receipt()
        return completedReceipt
    }
    func addPricingScheme(_ scheme: PricingScheme) {
        receipt.pricingSchemes.append(scheme)
    }
}

class Store {
    let version = "0.1"
    func helloWorld() -> String {
        return "Hello world"
    }
}

//extracredit implementation : 2-for-1 Pricing
protocol PricingScheme {
    func apply(to items: [SKU]) -> Int
}
//extracredit implementation : 2-for-1 Pricing
class TwoForOnePricing: PricingScheme {
    let itemName: String

    init(itemName: String) {
        self.itemName = itemName
    }

    func apply(to items: [SKU]) -> Int {
        let matchingItems = items.filter { $0.name == itemName }
        let count = matchingItems.count
        guard count >= 2 else {
            return matchingItems.reduce(0) { $0 + $1.price() }
        }
        let chargeableCount = (count / 2) + (count % 2)
        let pricePerItem = matchingItems.first!.price()
        return chargeableCount * pricePerItem
    }
}

