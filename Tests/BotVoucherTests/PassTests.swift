import BotVoucher
import XCTest

/// The real product page says 81,821 pesos after voucher, with a special voucher saving 1,669 for 1 more hour.
final class PassTests: XCTestCase {
    override func tearDown() { assertNoTapLandedByTheBottomBar() }

    func testOpensTheProductPageOfAnItemNamedInTheCartReadsItAndGoesBack() async throws {
        let phone = PretendShopee(cart: [cartNaming("Apple iPhone 17 Pro Max")], page: try savedCapture("product-page-special-voucher"))
        let rung = Rung()

        let result = try await pass(
            for: try target(#""afterVoucherPrice": {"highest": 78000}"#), on: phone, time: Waits().time, alarm: rung.alarm)

        XCTAssertEqual(result, .verdict(.noMatch(afterVoucherPrice: 81_821, specialVoucherSaving: 1_669)))
        XCTAssertEqual(phone.taps.count, 2)
        // First the name of the item where it was read, then the back arrow at the top left of the page.
        XCTAssertEqual(phone.taps[0].y, 0.4, accuracy: 0.03)
        XCTAssertEqual(phone.taps[1].x, 0.08, accuracy: 0.03)
        XCTAssertEqual(phone.taps[1].y, 0.135, accuracy: 0.03)
        XCTAssertEqual(rung.matches, [])
    }

    func testAMatchRingsTheAlarmAndLeavesTheProductPageOpenForTheUser() async throws {
        let phone = PretendShopee(cart: [cartNaming("Apple iPhone 17 Pro Max")], page: try savedCapture("product-page-special-voucher"))
        let rung = Rung()

        let result = try await pass(
            for: try target(#""afterVoucherPrice": {"highest": 82000}"#), on: phone, time: Waits().time, alarm: rung.alarm)

        let match = Match(item: "iPhone 17 Pro Max", afterVoucherPrice: 81_821, specialVoucherSaving: 1_669, timeLeft: "1 Hour")
        XCTAssertEqual(result, .verdict(.match(match)))
        XCTAssertEqual(rung.matches, [match])
        // Only the tap that opened the page. The deal stays on the screen while the alarm rings.
        XCTAssertEqual(phone.taps.count, 1)
    }
    func testScrollsDownTheCartUntilTheItemIsNamed() async throws {
        // The first two screens are the real cart with its products covered, so the item is not named on them.
        let phone = PretendShopee(
            cart: [
                try savedCapture("cart-items-covered"), try savedCapture("cart-items-covered"),
                cartNaming("Apple iPhone 17 Pro Max"),
            ], page: try savedCapture("product-page-special-voucher"))

        let result = try await pass(
            for: try target(#""afterVoucherPrice": {"highest": 78000}"#), on: phone, time: Waits().time, alarm: Rung().alarm)

        XCTAssertEqual(result, .verdict(.noMatch(afterVoucherPrice: 81_821, specialVoucherSaving: 1_669)))
        // Up to the top of the cart first, then down half a screen at a time.
        XCTAssertEqual(phone.scrolls, [-10, 0.5, 0.5])
    }

    func testAnItemNotNamedWithinTenScreensOfTheTopIsNotFoundAndNothingIsTapped() async throws {
        let phone = PretendShopee(cart: [try savedCapture("cart-items-covered")], page: try savedCapture("product-page-special-voucher"))

        let result = try await pass(
            for: try target(#""afterVoucherPrice": {"highest": 78000}"#), on: phone, time: Waits().time, alarm: Rung().alarm)

        XCTAssertEqual(result, .notFound)
        XCTAssertEqual(phone.scrolls.filter { $0 > 0 }.reduce(0, +), 10)
        XCTAssertEqual(phone.taps, [])
    }

    func testANameReadDownByTheBottomBarIsScrolledUpAndNotTappedThere() async throws {
        // Check Out sits in the bottom bar of the cart, so a name read that low is not safe to tap.
        let phone = PretendShopee(
            cart: [cartNaming("Apple iPhone 17 Pro Max", fromTop: 0.88), cartNaming("Apple iPhone 17 Pro Max", fromTop: 0.5)],
            page: try savedCapture("product-page-special-voucher"))

        _ = try await pass(
            for: try target(#""afterVoucherPrice": {"highest": 78000}"#), on: phone, time: Waits().time, alarm: Rung().alarm)

        XCTAssertEqual(phone.taps.count, 2)
        XCTAssertEqual(phone.taps[0].y, 0.5, accuracy: 0.03)
        XCTAssertTrue(phone.taps.allSatisfy { $0.y < lowestTap })
    }

    func testAPassThatMeetsAConnectionScreenGetsThePhoneBackFirst() async throws {
        let phone = PretendShopee(cart: [cartNaming("Apple iPhone 17 Pro Max")], page: try savedCapture("product-page-special-voucher"))
        phone.inTheWay = try savedCapture("mirroring-iphone-in-use")

        let result = try await pass(
            for: try target(#""afterVoucherPrice": {"highest": 78000}"#), on: phone, time: Waits().time, alarm: Rung().alarm)

        XCTAssertEqual(result, .verdict(.noMatch(afterVoucherPrice: 81_821, specialVoucherSaving: 1_669)))
        // The Connect button of the real screen, then the pass as usual.
        XCTAssertEqual(phone.taps.count, 3)
        XCTAssertEqual(phone.taps[0].y, 0.63, accuracy: 0.03)
    }

    func testAProductPageLeftOpenIsClosedBeforeLookingForTheItem() async throws {
        // A match leaves its page open, and so may the user.
        let phone = PretendShopee(cart: [cartNaming("Apple iPhone 17 Pro Max")], page: try savedCapture("product-page-special-voucher"))
        phone.onPage = true

        let result = try await pass(
            for: try target(#""afterVoucherPrice": {"highest": 78000}"#), on: phone, time: Waits().time, alarm: Rung().alarm)

        XCTAssertEqual(result, .verdict(.noMatch(afterVoucherPrice: 81_821, specialVoucherSaving: 1_669)))
        XCTAssertEqual(phone.taps.count, 3)
        XCTAssertEqual(phone.taps[0].x, 0.08, accuracy: 0.03)
        XCTAssertEqual(phone.taps[0].y, 0.135, accuracy: 0.03)
    }

    func testAScreenTheBotDoesNotKnowSuchAsAVerificationScreenIsNeverTapped() async throws {
        let phone = PretendShopee(cart: [cartNaming("Apple iPhone 17 Pro Max")], page: try savedCapture("product-page-special-voucher"))
        // No real capture of a verification screen exists, so one is drawn.
        phone.inTheWay = drawnCapture(saying: "Enter the code we sent you")

        let result = try await pass(
            for: try target(#""afterVoucherPrice": {"highest": 82000}"#), on: phone, time: Waits().time, alarm: Rung().alarm)

        XCTAssertEqual(result, .notReadable(expected: "the cart"))
        XCTAssertEqual(phone.taps, [])
        XCTAssertEqual(phone.scrolls, [])
    }

    func testAProductPageThatDoesNotNameTheItemIsNotJudged() async throws {
        // The tap opened some other product, whose price happens to be inside the range.
        let other = drawnCapture(lines: [("P100 After Voucher", 0.6), ("Some Other Product", 0.7), ("Add to Cart", 0.94)])
        let phone = PretendShopee(cart: [cartNaming("Apple iPhone 17 Pro Max")], page: other)
        let rung = Rung()

        let result = try await pass(
            for: try target(#""afterVoucherPrice": {"highest": 82000}"#), on: phone, time: Waits().time, alarm: rung.alarm)

        XCTAssertEqual(result, .notReadable(expected: "the product page of iPhone 17 Pro Max"))
        XCTAssertEqual(rung.matches, [])
    }

    func testStopsScrollingTheMomentTheCartIsNoLongerShowing() async throws {
        // Half a screen down, Shopee shows something else. No real capture of a verification screen exists, so one is drawn.
        let phone = PretendShopee(
            cart: [try savedCapture("cart-items-covered"), drawnCapture(saying: "Enter the code we sent you")],
            page: try savedCapture("product-page-special-voucher"))

        let result = try await pass(
            for: try target(#""afterVoucherPrice": {"highest": 82000}"#), on: phone, time: Waits().time, alarm: Rung().alarm)

        XCTAssertEqual(result, .notReadable(expected: "the cart"))
        XCTAssertEqual(phone.scrolls, [-10, 0.5])
        XCTAssertEqual(phone.taps, [])
    }

    func testANameHigherUpIsTappedEvenWhenAShorterOneSitsDownByTheBottomBar() async throws {
        let cart = drawnCapture(lines: [
            ("Shopping Cart (3)", 0.15), ("Apple iPhone 17 Pro Max 256GB", 0.4), ("Apple iPhone 17 Pro Max", 0.88),
        ])
        let phone = PretendShopee(cart: [cart], page: try savedCapture("product-page-special-voucher"))

        _ = try await pass(
            for: try target(#""afterVoucherPrice": {"highest": 78000}"#), on: phone, time: Waits().time, alarm: Rung().alarm)

        XCTAssertEqual(phone.scrolls, [])
        XCTAssertEqual(try XCTUnwrap(phone.taps.first).y, 0.4, accuracy: 0.03)
    }

    func testSaysSoWhenTheBackArrowDidNotBringTheCartBack() async throws {
        let phone = PretendShopee(cart: [cartNaming("Apple iPhone 17 Pro Max")], page: try savedCapture("product-page-special-voucher"))
        phone.backWorks = false

        let result = try await pass(
            for: try target(#""afterVoucherPrice": {"highest": 78000}"#), on: phone, time: Waits().time, alarm: Rung().alarm)

        XCTAssertEqual(result, .notReadable(expected: "the cart after going back"))
    }

}

extension PassTests {
    func testGoesOnTheMomentTheCartIsBackInsteadOfWaitingAFixedTime() async throws {
        let phone = PretendShopee(cart: [cartNaming("Apple iPhone 17 Pro Max")], page: try savedCapture("product-page-special-voucher"))
        let waits = Waits()

        _ = try await pass(
            for: try target(#""afterVoucherPrice": {"highest": 78000}"#), on: phone, time: waits.time, alarm: Rung().alarm)

        // Half a second until the page shows, 2.5 for its amounts, and half a second until the cart is back.
        // With fixed waits this was 6.
        XCTAssertEqual(waits.all.reduce(0, +), 3.5)
    }
}

extension PassTests {
    func testWaitsForAPhoneThatIsSlowToChangeScreens() async throws {
        let phone = PretendShopee(cart: [cartNaming("Apple iPhone 17 Pro Max")], page: try savedCapture("product-page-special-voucher"))
        // Eight looks are 4 seconds, longer than the 3 a fixed wait used to give a product page.
        phone.slowBy = 8
        let waits = Waits()

        let result = try await pass(
            for: try target(#""afterVoucherPrice": {"highest": 78000}"#), on: phone, time: waits.time, alarm: Rung().alarm)

        XCTAssertEqual(result, .verdict(.noMatch(afterVoucherPrice: 81_821, specialVoucherSaving: 1_669)))
        XCTAssertEqual(waits.all.reduce(0, +), 4.5 + 2.5 + 4.5)
    }

    func testGivesUpOnAScreenThatHasNotShownAfterTenSeconds() async throws {
        let phone = PretendShopee(cart: [cartNaming("Apple iPhone 17 Pro Max")], page: try savedCapture("product-page-special-voucher"))
        phone.slowBy = 100
        let waits = Waits()

        let result = try await pass(
            for: try target(#""afterVoucherPrice": {"highest": 78000}"#), on: phone, time: waits.time, alarm: Rung().alarm)

        XCTAssertEqual(result, .notReadable(expected: "the product page of iPhone 17 Pro Max"))
        XCTAssertEqual(waits.all.reduce(0, +), 10)
        XCTAssertEqual(phone.taps.count, 1)
    }
}

extension PassTests {
    func testGoesStraightToThePlaceWhereTheItemWasFoundLastTime() async throws {
        let covered = try savedCapture("cart-items-covered")
        let phone = PretendShopee(
            cart: [covered, covered, covered, covered, cartNaming("Apple iPhone 17 Pro Max")],
            page: try savedCapture("product-page-special-voucher"))
        let item = try target(#""afterVoucherPrice": {"highest": 78000}"#)
        let places = CartPlaces()

        _ = try await pass(for: item, on: phone, time: Waits().time, alarm: Rung().alarm, remembering: places)
        // The pass for another target item leaves the cart somewhere else.
        try await phone.scroll(by: -10)
        let later = Waits()
        let result = try await pass(for: item, on: phone, time: later.time, alarm: Rung().alarm, remembering: places)

        XCTAssertEqual(result, .verdict(.noMatch(afterVoucherPrice: 81_821, specialVoucherSaving: 1_669)))
        // The first pass walked down half a screen at a time. The second went there in one scroll.
        XCTAssertEqual(phone.scrolls, [-10, 0.5, 0.5, 0.5, 0.5, -10, -10, 2])
        XCTAssertEqual(places.screensDown, ["iPhone 17 Pro Max": 2])
        XCTAssertEqual(later.all.reduce(0, +), 1 + 3.5)
    }
}

extension PassTests {
    func testWalksDownFromTheTopAgainWhenTheItemIsNoLongerAtItsPlace() async throws {
        let covered = try savedCapture("cart-items-covered")
        let phone = PretendShopee(
            cart: [covered, covered, covered, covered, cartNaming("Apple iPhone 17 Pro Max")],
            page: try savedCapture("product-page-special-voucher"))
        let places = CartPlaces()
        // The item was a screen down, and things added to the cart since have pushed it to two.
        places.screensDown["iPhone 17 Pro Max"] = 1

        let result = try await pass(
            for: try target(#""afterVoucherPrice": {"highest": 78000}"#), on: phone, time: Waits().time, alarm: Rung().alarm,
            remembering: places)

        XCTAssertEqual(result, .verdict(.noMatch(afterVoucherPrice: 81_821, specialVoucherSaving: 1_669)))
        XCTAssertEqual(phone.scrolls, [-10, 1, -10, 0.5, 0.5, 0.5, 0.5])
        XCTAssertEqual(places.screensDown, ["iPhone 17 Pro Max": 2])
    }
}

extension PassTests {
    func testAScreenThatCoversTheProductPageWhileItsAmountsAreWaitedForIsNotReadOrTapped() async throws {
        let phone = PretendShopee(cart: [cartNaming("Apple iPhone 17 Pro Max")], page: try savedCapture("product-page-special-voucher"))
        // The first look is at the cart and the second finds the page. The third comes after the wait for its amounts.
        // No real capture of a verification screen exists, so one is drawn.
        phone.drops = (atLook: 3, to: drawnCapture(saying: "Enter the code we sent you"))

        let result = try await pass(
            for: try target(#""afterVoucherPrice": {"highest": 78000}"#), on: phone, time: Waits().time, alarm: Rung().alarm)

        XCTAssertEqual(result, .notReadable(expected: "the product page of iPhone 17 Pro Max"))
        // Only the tap that opened the page. The back arrow is not tapped on a screen the bot does not know.
        XCTAssertEqual(phone.taps.count, 1)
    }
}

extension PassTests {
    func testForgetsThePlaceOfAnItemThatIsNoLongerThere() async throws {
        let phone = PretendShopee(cart: [try savedCapture("cart-items-covered")], page: try savedCapture("product-page-special-voucher"))
        let places = CartPlaces()
        places.screensDown["iPhone 17 Pro Max"] = 2

        let result = try await pass(
            for: try target(#""afterVoucherPrice": {"highest": 78000}"#), on: phone, time: Waits().time, alarm: Rung().alarm,
            remembering: places)

        // Kept, the place would cost two scrolls and a look on every later pass before the walk.
        XCTAssertEqual(result, .notFound)
        XCTAssertEqual(places.screensDown, [:])
    }
}

/// A stand-in for a screen of the cart that names one product. No real capture of the cart with a target
/// item on it exists yet.
func cartNaming(_ product: String, fromTop: Double = 0.4) -> CGImage {
    drawnCapture(lines: [("Shopping Cart (3)", 0.15), (product, fromTop), ("Check Out (0)", 0.92)])
}

/// A stand-in for Shopee on the phone. The cart is a list of screens to scroll through, a tap on the cart
/// opens the product page, and a tap on the product page goes back to the cart.
final class PretendShopee: Phone {
    /// Every pretend Shopee a test made, so that the test can end by looking at all their taps.
    static var made: [PretendShopee] = []

    private let cart: [CGImage]
    /// What the product page shows on each look at it. The last one stays.
    private var pages: [CGImage]
    private var scrolledTo = 0
    var onPage = false
    /// A screen that is in the way of Shopee until it is tapped, such as a connection screen.
    var inTheWay: CGImage?
    /// Whether a tap on the product page goes back to the cart, as the back arrow does.
    var backWorks = true
    /// Whether the screen in the way stays there however often it is tapped.
    var inTheWayStays = false
    /// How many looks a screen stays as it was after a tap changed it, as on a slow phone.
    var slowBy = 0
    private var lagging: (screen: CGImage, looks: Int)?
    private var lastShown: CGImage?
    /// A screen that gets in the way at the given look at the phone, counted from 1.
    var drops: (atLook: Int, to: CGImage)?
    private var looks = 0
    var looksSoFar: Int { looks }
    private(set) var taps: [CGPoint] = []
    private(set) var scrolls: [Double] = []

    init(cart: [CGImage], pages: [CGImage]) {
        self.cart = cart
        self.pages = pages
        Self.made.append(self)
    }

    convenience init(cart: [CGImage], page: CGImage) {
        self.init(cart: cart, pages: [page])
    }

    func capture() async throws -> CGImage {
        looks += 1
        if let drops, drops.atLook == looks { inTheWay = drops.to }
        if let inTheWay { return inTheWay }
        if let still = lagging {
            lagging = still.looks > 1 ? (still.screen, still.looks - 1) : nil
            return still.screen
        }
        let shown = onPage ? (pages.count > 1 ? pages.removeFirst() : pages[0]) : cart[scrolledTo]
        lastShown = shown
        return shown
    }

    func tap(_ point: CGPoint) async throws {
        taps.append(point)
        if inTheWay != nil {
            // Only a tap on its button, in the middle of the screen, sends it away. The back arrow does not.
            if !inTheWayStays, abs(point.x - 0.5) < 0.2 { inTheWay = nil }
        } else if !onPage || backWorks {
            onPage.toggle()
            if slowBy > 0, let lastShown { lagging = (lastShown, slowBy) }
        }
    }

    func scroll(by screens: Double) async throws {
        scrolls.append(screens)
        // Up goes to the top of the cart, and every half screen down shows its next screen.
        scrolledTo = screens < 0 ? 0 : min(scrolledTo + Int((screens / 0.5).rounded()), cart.count - 1)
    }
}

/// Check Out in the cart and Buy with Voucher on a product page are in the bottom bar. No test may end with
/// a tap down there, whatever else it was about.
func assertNoTapLandedByTheBottomBar(file: StaticString = #filePath, line: UInt = #line) {
    for phone in PretendShopee.made {
        XCTAssertTrue(phone.taps.allSatisfy { $0.y < lowestTap }, "a tap landed by the bottom bar", file: file, line: line)
    }
    PretendShopee.made = []
}

/// A stand-in for the alarm. It remembers what it was told, and returns at once as if Return was pressed.
final class Rung {
    private(set) var matches: [Match] = []
    var alarm: Alarm { { self.matches.append($0) } }
}
