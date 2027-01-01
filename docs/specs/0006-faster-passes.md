# Faster passes

## Problem

A pass spends almost all of its time waiting. Measured on this Mac, reading a capture takes about 100 milliseconds. A pass reads four captures and then waits 6 seconds, 3 for the product page to open and 3 for the cart to come back, whether or not the screen was there sooner. Those waits are guesses.

A fixed wait is also too short when the phone is slow. A product page that takes 4 seconds to open counts as a screen that cannot be read.

Finding an item far down the cart is slower still. Every pass that does not find the item on the screen goes to the top and walks down half a screen at a time, with a second's wait at each step.

## Solution

The bot looks at the phone every half second while it waits for a screen, and goes on the moment the screen shows. It gives up after 10 seconds.

A run remembers how far down the cart each target item was found by walking, and the next pass goes to the top and from there to that place in one scroll.

A capture that has not changed since the last look is not read again.

## Decisions

- Waiting for the cart is a look every half second until it shows. The cart has a title to know it by, so this is safe to hurry.
- A product page is waited for the same way, up to 10 seconds. Once it shows, its amounts are still given 2.5 seconds before they are read, because a price can show up after the page does. A page that opens at once is therefore read after 3 seconds, the same as before.
- A remembered place is only a hint. If the item is not named there, the pass goes back to the top and walks down as before.
- Only the last capture is remembered, with what was read on it.
- The waits stay guesses until they are timed on the real phone. None of this makes a pass read a price sooner than it did.

## Tests

Time is handed in, so a test counts the seconds a pass waited. The stand-in for Shopee can be slow to change screens, and its cart has several screens to scroll through.

## Not in this change

- Reading a product page sooner than 3 seconds after the tap.
- Reading only a part of a capture.
- A faster scroll of the cart.

## How it has held up

Measured on the Mac, with a small program run by hand:

- Reading the real product page capture, 410 by 898 pixels, takes about 100 milliseconds once the first read is done. The first read of a program takes about 320.
- Comparing the pixels of two captures takes under a millisecond.
- The faster reading level of macOS takes 15 milliseconds but read 17 pieces of text where the accurate one read 26, so it is not used.

Measured in the tests, on the clock handed in:

- A pass whose screens show at once waits 3.5 seconds. It was 6.
- A phone that takes 4 seconds to change screens is waited for. Before, its product page counted as a screen that cannot be read.
- A screen that has not shown after 10 seconds is given up on, with one tap made and no more.
- An item two screens down is reached in one scroll on its second pass, and the pass waits 4.5 seconds. Walking down took five looks a second apart before the page was even opened.
- An item that is no longer at its place is found again by walking down from the top, and its new place is remembered.

The tests themselves got faster. The whole suite took 25 seconds for 70 tests before, and takes 11 for 76 now, because the same fixture is no longer read again and again.

Not seen on the real phone, which was not connected:

- Whether one scroll of two screens ends where four scrolls of half a screen do. If it does not, the pass falls back to walking down.
- Whether a capture of a screen that has not changed really has the same pixels. If it never does, nothing is lost but the saving.
- Whether 2.5 seconds is enough for a price to show. It is the same 3 seconds after the tap as before for a page that opens at once.

What the code review changed:

- The product page is looked at once more right before its amounts are read. Without that, a screen that covered the page during the 2.5 seconds would have been read as no match and its top left corner tapped as if it were the back arrow.
- A place that no longer holds its item is forgotten, and a place at the very top is not tried, since the walk starts there.
- Two captures count as the same only when their height matches too.

Known limits:

- An item found on the screen the cart was already showing has no place remembered, because how far down that screen is was not counted.
- A capture that has not changed is not read a second time, so the second read of a match repeats the first when nothing on the page moved. This rests on macOS reading the same pixels the same way, which was not tested.
