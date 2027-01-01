# Faster passes

## Problem

A pass spends almost all of its time waiting. Measured on this Mac, reading a capture takes about 100 milliseconds. A pass reads four captures and then waits 6 seconds, 3 for the product page to open and 3 for the cart to come back, whether or not the screen was there sooner. Those waits are guesses.

A fixed wait is also too short when the phone is slow. A product page that takes 4 seconds to open counts as a screen that cannot be read.

Finding an item far down the cart is slower still. Every pass that does not find the item on the screen goes to the top and walks down half a screen at a time, with a second's wait at each step.

## Solution

The bot looks at the phone every half second while it waits for a screen, and goes on the moment the screen shows. It gives up after 10 seconds.

A run remembers how far down the cart each target item was found, and the next pass goes straight there.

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
