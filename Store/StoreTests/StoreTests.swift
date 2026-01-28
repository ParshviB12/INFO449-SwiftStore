//
//  StoreTests.swift
//  StoreTests
//
//  Created by Ted Neward on 2/29/24.
//

import XCTest

final class StoreTests: XCTestCase {

    var register = Register()

    override func setUpWithError() throws {
        register = Register()
    }

    override func tearDownWithError() throws { }

    func testBaseline() throws {
        XCTAssertEqual("0.1", Store().version)
        XCTAssertEqual("Hello world", Store().helloWorld())
    }
    
    func testOneItem() {
        register.scan(Item(name: "Beans (8oz Can)", priceEach: 199))
        XCTAssertEqual(199, register.subtotal())
        
        let receipt = register.total()
        XCTAssertEqual(199, receipt.total())

        let expectedReceipt = """
Receipt:
Beans (8oz Can): $1.99
------------------
TOTAL: $1.99
"""
        XCTAssertEqual(expectedReceipt, receipt.output())
    }
    
    func testThreeSameItems() {
        register.scan(Item(name: "Beans (8oz Can)", priceEach: 199))
        register.scan(Item(name: "Beans (8oz Can)", priceEach: 199))
        register.scan(Item(name: "Beans (8oz Can)", priceEach: 199))
        XCTAssertEqual(199 * 3, register.subtotal())
    }
    
    func testThreeDifferentItems() {
        register.scan(Item(name: "Beans (8oz Can)", priceEach: 199))
        XCTAssertEqual(199, register.subtotal())
        register.scan(Item(name: "Pencil", priceEach: 99))
        XCTAssertEqual(298, register.subtotal())
        register.scan(Item(name: "Granols Bars (Box, 8ct)", priceEach: 499))
        XCTAssertEqual(797, register.subtotal())
        
        let receipt = register.total()
        XCTAssertEqual(797, receipt.total())

        let expectedReceipt = """
Receipt:
Beans (8oz Can): $1.99
Pencil: $0.99
Granols Bars (Box, 8ct): $4.99
------------------
TOTAL: $7.97
"""
        XCTAssertEqual(expectedReceipt, receipt.output())
    }
    
    //tested implemented by Parshvi Balu
    func testNoItems() {
        XCTAssertEqual(0, register.subtotal())
        let receipt = register.total()
        XCTAssertEqual(0, receipt.total())
        XCTAssertEqual([], receipt.items().map { $0.name })
        
        let expectedReceipt = """
Receipt:
------------------
TOTAL: $0.00
"""
        XCTAssertEqual(expectedReceipt, receipt.output())
    }
    
    func testReceiptResets() {
       let item = Item(name: "Beans (8oz Can)", priceEach: 199)
       register.scan(item)
       XCTAssertEqual(199, register.subtotal())

       _ = register.total()
       XCTAssertEqual(0, register.subtotal()) 

       let newItem = Item(name: "Pencil", priceEach: 99)
       register.scan(newItem)
       XCTAssertEqual(99, register.subtotal())
   }
    
    //extracredit implementation : 2-for-1 Pricing
    func testTwoForOnePricing() {
        let item = Item(name: "Beans (8oz Can)", priceEach: 199)
        
        register.scan(item)
        register.scan(item)
        register.scan(item)
        
        let scheme = TwoForOnePricing(itemName: "Beans (8oz Can)")
        register.addPricingScheme(scheme)
        
        XCTAssertEqual(199 * 2, register.subtotal())
        
        let receipt = register.total()
        XCTAssertEqual(199 * 2, receipt.total())
        
        let expectedReceipt = """
    Receipt:
    Beans (8oz Can): $1.99
    Beans (8oz Can): $1.99
    Beans (8oz Can): $1.99
    ------------------
    TOTAL: $3.98
    """
        XCTAssertEqual(expectedReceipt, receipt.output())
    }

}
