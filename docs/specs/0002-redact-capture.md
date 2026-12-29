# Redact a capture

## Problem

Captures of the real phone are kept in the repo as test fixtures, and the repo is public. A capture can show a name, an address or a phone number. Today the only way to cover them is to open an image editor, and nothing checks that the cover worked.

## Solution

A redact command covers parts of a capture and saves the result to a new file.

- The user names words, and every piece of text that contains them is covered.
- The user can also give an area by its place, for a photo or anything the bot cannot read.
- When named words are not found, the command fails and saves nothing.

## Decisions

- Covered parts are filled with solid black. A blur can sometimes be undone, and black cannot.
- Words are found by reading the capture the same way the bot reads the phone, without regard to case. A piece of text that contains the words is covered whole.
- The cover is a little bigger than the text, because the box around recognised text is tight.
- An area is given as fractions of the capture from the top left, the same measure a tap takes.
- The original file is never changed. The user deletes it when they are sure.

## Tests

- Named words can no longer be read on the result, and the other text still can.
- An area is covered, and text outside it can still be read.
- Words that are not found fail.

## How it has held up

On 29 December 2026, on a capture of the iPhone Not Found screen, which shows the phone's name:

- Naming a word from the line with the name covered that whole line, and inspect could no longer read it.
- The cover also clipped the top of the next line, because the lines sit close together. That line then read as nonsense. Covering too much is the safe side, so it stays.
- Words that are not on the capture failed with an error, and no file was saved.
- Saving over the capture itself was refused.
- An area around the Try Again button covered the button and left the lines above it readable.

## Not in this change

Finding personal details by itself. Blurring. Covering several files in one go.
